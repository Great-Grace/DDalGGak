#include "include/DDalGGakRealtime.h"

#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>

enum {
    DDG_MAX_PROFILES = 16,
    DDG_MAX_SAMPLES_PER_PROFILE = 16,
    DDG_TRIGGER_QUEUE_CAPACITY = 512
};

typedef struct {
    float *frames;
    uint32_t frame_count;
} DDGRealtimeSample;

typedef struct {
    DDGRealtimeSample samples[DDG_MAX_SAMPLES_PER_PROFILE];
    uint32_t sample_count;
    uint32_t next_sample_index;
} DDGRealtimeProfile;

typedef struct {
    const float *frames;
    uint32_t frame_count;
    uint32_t position;
    int active;
} DDGRealtimeVoice;

struct DDGRealtimeAudioEngine {
    DDGRealtimeProfile profiles[DDG_MAX_PROFILES];
    uint32_t profile_count;
    DDGRealtimeVoice *voices;
    uint32_t max_voices;
    uint32_t voice_cursor;
    atomic_uint write_index;
    atomic_uint read_index;
    atomic_uint dropped_triggers;
    uint32_t triggers[DDG_TRIGGER_QUEUE_CAPACITY];
};

static float DDGSoftLimit(float sample) {
    if (sample > 0.98f) {
        return 0.98f;
    }
    if (sample < -0.98f) {
        return -0.98f;
    }
    return sample;
}

DDGRealtimeAudioEngine *DDGRealtimeAudioCreate(uint32_t profile_count, uint32_t max_voices) {
    if (profile_count == 0 || profile_count > DDG_MAX_PROFILES) {
        return NULL;
    }

    DDGRealtimeAudioEngine *engine = calloc(1, sizeof(DDGRealtimeAudioEngine));
    if (engine == NULL) {
        return NULL;
    }

    engine->voices = calloc(max_voices > 0 ? max_voices : 1, sizeof(DDGRealtimeVoice));
    if (engine->voices == NULL) {
        free(engine);
        return NULL;
    }

    engine->profile_count = profile_count;
    engine->max_voices = max_voices > 0 ? max_voices : 1;
    atomic_init(&engine->write_index, 0);
    atomic_init(&engine->read_index, 0);
    atomic_init(&engine->dropped_triggers, 0);
    return engine;
}

void DDGRealtimeAudioDestroy(DDGRealtimeAudioEngine *engine) {
    if (engine == NULL) {
        return;
    }

    for (uint32_t profile_index = 0; profile_index < engine->profile_count; profile_index++) {
        DDGRealtimeProfile *profile = &engine->profiles[profile_index];
        for (uint32_t sample_index = 0; sample_index < profile->sample_count; sample_index++) {
            free(profile->samples[sample_index].frames);
        }
    }

    free(engine->voices);
    free(engine);
}

int DDGRealtimeAudioSetSample(
    DDGRealtimeAudioEngine *engine,
    uint32_t profile_index,
    uint32_t sample_index,
    const float *samples,
    uint32_t frame_count
) {
    if (engine == NULL || samples == NULL || frame_count == 0) {
        return 0;
    }
    if (profile_index >= engine->profile_count || sample_index >= DDG_MAX_SAMPLES_PER_PROFILE) {
        return 0;
    }

    float *copy = malloc(sizeof(float) * frame_count);
    if (copy == NULL) {
        return 0;
    }
    memcpy(copy, samples, sizeof(float) * frame_count);

    DDGRealtimeProfile *profile = &engine->profiles[profile_index];
    free(profile->samples[sample_index].frames);
    profile->samples[sample_index].frames = copy;
    profile->samples[sample_index].frame_count = frame_count;
    if (sample_index + 1 > profile->sample_count) {
        profile->sample_count = sample_index + 1;
    }
    return 1;
}

uint32_t DDGRealtimeAudioSampleCount(DDGRealtimeAudioEngine *engine, uint32_t profile_index) {
    if (engine == NULL || profile_index >= engine->profile_count) {
        return 0;
    }
    return engine->profiles[profile_index].sample_count;
}

int DDGRealtimeAudioEnqueue(DDGRealtimeAudioEngine *engine, uint32_t profile_index) {
    if (engine == NULL || profile_index >= engine->profile_count) {
        return 0;
    }

    unsigned int write_index = atomic_load_explicit(&engine->write_index, memory_order_relaxed);
    unsigned int read_index = atomic_load_explicit(&engine->read_index, memory_order_acquire);
    unsigned int next_write_index = (write_index + 1) % DDG_TRIGGER_QUEUE_CAPACITY;
    if (next_write_index == read_index) {
        atomic_fetch_add_explicit(&engine->dropped_triggers, 1, memory_order_relaxed);
        return 0;
    }

    engine->triggers[write_index] = profile_index;
    atomic_store_explicit(&engine->write_index, next_write_index, memory_order_release);
    return 1;
}

uint32_t DDGRealtimeAudioDroppedTriggerCount(DDGRealtimeAudioEngine *engine) {
    if (engine == NULL) {
        return 0;
    }
    return atomic_load_explicit(&engine->dropped_triggers, memory_order_relaxed);
}

static void DDGStartVoice(DDGRealtimeAudioEngine *engine, uint32_t profile_index) {
    DDGRealtimeProfile *profile = &engine->profiles[profile_index];
    if (profile->sample_count == 0) {
        return;
    }

    DDGRealtimeSample *sample = &profile->samples[profile->next_sample_index % profile->sample_count];
    profile->next_sample_index = (profile->next_sample_index + 1) % profile->sample_count;
    if (sample->frames == NULL || sample->frame_count == 0) {
        return;
    }

    uint32_t voice_index = engine->voice_cursor % engine->max_voices;
    for (uint32_t index = 0; index < engine->max_voices; index++) {
        uint32_t candidate = (engine->voice_cursor + index) % engine->max_voices;
        if (!engine->voices[candidate].active) {
            voice_index = candidate;
            break;
        }
    }
    engine->voice_cursor = (voice_index + 1) % engine->max_voices;

    DDGRealtimeVoice *voice = &engine->voices[voice_index];
    voice->frames = sample->frames;
    voice->frame_count = sample->frame_count;
    voice->position = 0;
    voice->active = 1;
}

static void DDGDrainTriggers(DDGRealtimeAudioEngine *engine) {
    unsigned int read_index = atomic_load_explicit(&engine->read_index, memory_order_relaxed);
    unsigned int write_index = atomic_load_explicit(&engine->write_index, memory_order_acquire);

    while (read_index != write_index) {
        uint32_t profile_index = engine->triggers[read_index];
        if (profile_index < engine->profile_count) {
            DDGStartVoice(engine, profile_index);
        }
        read_index = (read_index + 1) % DDG_TRIGGER_QUEUE_CAPACITY;
        atomic_store_explicit(&engine->read_index, read_index, memory_order_release);
    }
}

void DDGRealtimeAudioRenderPlanar(
    DDGRealtimeAudioEngine *engine,
    float * const *channels,
    uint32_t channel_count,
    uint32_t frame_count
) {
    if (channels == NULL || channel_count == 0 || frame_count == 0) {
        return;
    }

    for (uint32_t channel_index = 0; channel_index < channel_count; channel_index++) {
        if (channels[channel_index] != NULL) {
            memset(channels[channel_index], 0, sizeof(float) * frame_count);
        }
    }

    if (engine == NULL) {
        return;
    }

    DDGDrainTriggers(engine);

    for (uint32_t frame_index = 0; frame_index < frame_count; frame_index++) {
        float mixed = 0.0f;
        for (uint32_t voice_index = 0; voice_index < engine->max_voices; voice_index++) {
            DDGRealtimeVoice *voice = &engine->voices[voice_index];
            if (!voice->active || voice->frames == NULL) {
                continue;
            }
            if (voice->position >= voice->frame_count) {
                voice->active = 0;
                continue;
            }
            mixed += voice->frames[voice->position++];
            if (voice->position >= voice->frame_count) {
                voice->active = 0;
            }
        }

        mixed = DDGSoftLimit(mixed * 0.72f);
        for (uint32_t channel_index = 0; channel_index < channel_count; channel_index++) {
            if (channels[channel_index] != NULL) {
                channels[channel_index][frame_index] = mixed;
            }
        }
    }
}

void DDGRealtimeAudioRenderAudioBufferList(
    DDGRealtimeAudioEngine *engine,
    AudioBufferList *audio_buffer_list,
    uint32_t frame_count
) {
    if (audio_buffer_list == NULL) {
        return;
    }

    float *channels[8] = {0};
    uint32_t channel_count = audio_buffer_list->mNumberBuffers;
    if (channel_count > 8) {
        channel_count = 8;
    }

    for (uint32_t index = 0; index < channel_count; index++) {
        channels[index] = (float *)audio_buffer_list->mBuffers[index].mData;
    }

    DDGRealtimeAudioRenderPlanar(engine, channels, channel_count, frame_count);
}
