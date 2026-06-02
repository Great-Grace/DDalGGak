#ifndef DDALGGAK_REALTIME_H
#define DDALGGAK_REALTIME_H

#include <CoreAudio/CoreAudioTypes.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct DDGRealtimeAudioEngine DDGRealtimeAudioEngine;

DDGRealtimeAudioEngine *DDGRealtimeAudioCreate(uint32_t profile_count, uint32_t max_voices);
void DDGRealtimeAudioDestroy(DDGRealtimeAudioEngine *engine);

int DDGRealtimeAudioSetSample(
    DDGRealtimeAudioEngine *engine,
    uint32_t profile_index,
    uint32_t sample_index,
    const float *samples,
    uint32_t frame_count
);

uint32_t DDGRealtimeAudioSampleCount(DDGRealtimeAudioEngine *engine, uint32_t profile_index);
int DDGRealtimeAudioEnqueue(DDGRealtimeAudioEngine *engine, uint32_t profile_index);
uint32_t DDGRealtimeAudioDroppedTriggerCount(DDGRealtimeAudioEngine *engine);

void DDGRealtimeAudioRenderPlanar(
    DDGRealtimeAudioEngine *engine,
    float * const *channels,
    uint32_t channel_count,
    uint32_t frame_count
);

void DDGRealtimeAudioRenderAudioBufferList(
    DDGRealtimeAudioEngine *engine,
    AudioBufferList *audio_buffer_list,
    uint32_t frame_count
);

#ifdef __cplusplus
}
#endif

#endif
