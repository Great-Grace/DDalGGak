// Web Audio API engine with real studio-recorded mechanical switch samples
// and procedural synthesis fallback.

class SwitchAudioEngine {
  constructor() {
    this.ctx = null
    this.analyser = null
    this.masterGain = null
    this.compressor = null
    this.noiseBuffer = null
    this.sampleBuffers = {}
    this.roundRobinIndices = {}
    this.isLoadingSamples = false
    this.samplesLoaded = false
    this.isInitialized = false
    this.volume = 0.90
  }

  init() {
    if (this.isInitialized) return
    const AudioCtx = window.AudioContext || window.webkitAudioContext
    if (!AudioCtx) return

    this.ctx = new AudioCtx()
    this.compressor = this.ctx.createDynamicsCompressor()
    this.compressor.threshold.setValueAtTime(-12, this.ctx.currentTime)
    this.compressor.knee.setValueAtTime(20, this.ctx.currentTime)
    this.compressor.ratio.setValueAtTime(6, this.ctx.currentTime)
    this.compressor.attack.setValueAtTime(0.002, this.ctx.currentTime)
    this.compressor.release.setValueAtTime(0.05, this.ctx.currentTime)

    this.analyser = this.ctx.createAnalyser()
    this.analyser.fftSize = 256
    this.analyser.smoothingTimeConstant = 0.8

    this.masterGain = this.ctx.createGain()
    this.masterGain.gain.setValueAtTime(this.volume, this.ctx.currentTime)

    this.masterGain.connect(this.compressor)
    this.compressor.connect(this.analyser)
    this.analyser.connect(this.ctx.destination)

    this.createNoiseBuffer()
    this.preloadSamples()
    this.isInitialized = true
  }

  ensureContext() {
    if (!this.isInitialized) {
      this.init()
    }
    if (this.ctx && this.ctx.state === 'suspended') {
      this.ctx.resume()
    }
  }

  createNoiseBuffer() {
    if (!this.ctx) return
    const bufferSize = this.ctx.sampleRate * 0.5
    const buffer = this.ctx.createBuffer(1, bufferSize, this.ctx.sampleRate)
    const output = buffer.getChannelData(0)
    for (let i = 0; i < bufferSize; i++) {
      output[i] = Math.random() * 2 - 1
    }
    this.noiseBuffer = buffer
  }

  async preloadSamples() {
    if (this.isLoadingSamples || this.samplesLoaded) return
    this.isLoadingSamples = true

    const profiles = ['blue', 'brown', 'red', 'thock']
    const categories = ['standard', 'spacebar', 'enterBackspace', 'modifier']

    const loadBuffer = async (url) => {
      try {
        const res = await fetch(url)
        if (!res.ok) return null
        const arrayBuf = await res.arrayBuffer()
        return await this.ctx.decodeAudioData(arrayBuf)
      } catch {
        return null
      }
    }

    for (const profile of profiles) {
      this.sampleBuffers[profile] = {}
      this.roundRobinIndices[profile] = {}

      for (const cat of categories) {
        this.sampleBuffers[profile][cat] = []
        this.roundRobinIndices[profile][cat] = 0

        if (cat === 'standard') {
          for (let i = 1; i <= 6; i++) {
            const num = String(i).padStart(2, '0')
            const url = `/sounds/${profile}/standard_${num}.mp3`
            const buf = await loadBuffer(url)
            if (buf) this.sampleBuffers[profile][cat].push(buf)
          }
        } else {
          const url = `/sounds/${profile}/${cat}.mp3`
          const buf = await loadBuffer(url)
          if (buf) this.sampleBuffers[profile][cat].push(buf)
        }
      }
    }

    this.samplesLoaded = true
    this.isLoadingSamples = false
  }

  getPanForKey(keyCode) {
    const leftKeys = ['KeyQ', 'KeyA', 'KeyZ', 'Digit1', 'Backquote', 'Tab', 'CapsLock', 'ShiftLeft', 'ControlLeft', 'AltLeft', 'MetaLeft']
    const midLeftKeys = ['KeyW', 'KeyS', 'KeyX', 'Digit2', 'Digit3', 'KeyE', 'KeyD', 'KeyC']
    const midRightKeys = ['KeyU', 'KeyJ', 'KeyM', 'Digit7', 'Digit8', 'KeyI', 'KeyK', 'Comma']
    const rightKeys = ['KeyO', 'KeyL', 'Period', 'Digit9', 'Digit0', 'KeyP', 'Semicolon', 'Slash', 'Quote', 'BracketLeft', 'BracketRight', 'Enter', 'Backspace', 'ShiftRight', 'MetaRight', 'AltRight', 'ControlRight']

    if (leftKeys.includes(keyCode)) return -0.22
    if (midLeftKeys.includes(keyCode)) return -0.11
    if (midRightKeys.includes(keyCode)) return 0.11
    if (rightKeys.includes(keyCode)) return 0.22
    return 0.0
  }

  getCategory(keyCode) {
    if (keyCode === 'Space') return 'spacebar'
    if (['Enter', 'Backspace', 'Tab', 'Escape'].includes(keyCode)) return 'enterBackspace'
    if (['ShiftLeft', 'ShiftRight', 'ControlLeft', 'ControlRight', 'AltLeft', 'AltRight', 'MetaLeft', 'MetaRight'].includes(keyCode)) return 'modifier'
    return 'standard'
  }

  play(profileId = 'blue', keyCode = 'KeyA') {
    this.ensureContext()
    if (!this.ctx) return

    const now = this.ctx.currentTime
    const category = this.getCategory(keyCode)
    const panVal = this.getPanForKey(keyCode)

    let panner = null
    if (this.ctx.createStereoPanner) {
      panner = this.ctx.createStereoPanner()
      panner.pan.setValueAtTime(panVal, now)
      panner.connect(this.masterGain)
    }
    const outputNode = panner || this.masterGain

    // Try playing real recorded switch buffer
    const buffers = this.sampleBuffers[profileId]?.[category]
    if (buffers && buffers.length > 0) {
      const idx = this.roundRobinIndices[profileId][category] % buffers.length
      this.roundRobinIndices[profileId][category] = (idx + 1) % buffers.length
      const buffer = buffers[idx]

      const source = this.ctx.createBufferSource()
      source.buffer = buffer

      // Subtle human micro-jitter in pitch (+-2%) for organic realism
      const pitchJitter = 1.0 + (Math.random() * 2 - 1) * 0.025
      source.playbackRate.setValueAtTime(pitchJitter, now)

      source.connect(outputNode)
      source.start(now)
      return
    }

    // Fallback: Real mechanical procedural synthesis (no electronic drums)
    const jitter = (amount) => 1.0 + (Math.random() * 2 - 1) * amount
    switch (profileId) {
      case 'blue':
        this.synthesizeBlue(now, category, jitter, outputNode)
        break
      case 'brown':
        this.synthesizeBrown(now, category, jitter, outputNode)
        break
      case 'red':
        this.synthesizeRed(now, category, jitter, outputNode)
        break
      case 'thock':
        this.synthesizeThock(now, category, jitter, outputNode)
        break
      default:
        this.synthesizeBlue(now, category, jitter, outputNode)
    }
  }

  // --- Real Mechanical Fallback Synthesizers (Acoustic Resonance, NO Sine 808 Drums) ---

  synthesizeBlue(now, category, jitter, out) {
    const isSpace = category === 'spacebar'
    const freqMult = isSpace ? 0.8 : 1.0
    const duration = isSpace ? 0.09 : 0.06

    // Crisp click jacket snap
    const clickOsc = this.ctx.createOscillator()
    const clickGain = this.ctx.createGain()
    clickOsc.type = 'triangle'
    clickOsc.frequency.setValueAtTime(3200 * freqMult * jitter(0.04), now)
    clickGain.gain.setValueAtTime(0.7, now)
    clickGain.gain.exponentialRampToValueAtTime(0.001, now + 0.015)
    clickOsc.connect(clickGain)
    clickGain.connect(out)
    clickOsc.start(now)
    clickOsc.stop(now + 0.02)

    // Keycap bottom-out clack
    const clackOsc = this.ctx.createOscillator()
    const clackGain = this.ctx.createGain()
    clackOsc.type = 'sine'
    clackOsc.frequency.setValueAtTime(650 * freqMult * jitter(0.03), now)
    clackGain.gain.setValueAtTime(0.5, now)
    clackGain.gain.exponentialRampToValueAtTime(0.001, now + duration)
    clackOsc.connect(clackGain)
    clackGain.connect(out)
    clackOsc.start(now)
    clackOsc.stop(now + duration)
  }

  synthesizeBrown(now, category, jitter, out) {
    const isSpace = category === 'spacebar'
    const freqMult = isSpace ? 0.8 : 1.0
    const duration = isSpace ? 0.08 : 0.05

    // Tactile leaf contact transient
    const leafOsc = this.ctx.createOscillator()
    const leafGain = this.ctx.createGain()
    leafOsc.type = 'triangle'
    leafOsc.frequency.setValueAtTime(1400 * freqMult * jitter(0.04), now)
    leafGain.gain.setValueAtTime(0.5, now)
    leafGain.gain.exponentialRampToValueAtTime(0.001, now + 0.018)
    leafOsc.connect(leafGain)
    leafGain.connect(out)
    leafOsc.start(now)
    leafOsc.stop(now + 0.022)

    // Housing bottom-out
    const bodyOsc = this.ctx.createOscillator()
    const bodyGain = this.ctx.createGain()
    bodyOsc.type = 'sine'
    bodyOsc.frequency.setValueAtTime(450 * freqMult * jitter(0.03), now)
    bodyGain.gain.setValueAtTime(0.55, now)
    bodyGain.gain.exponentialRampToValueAtTime(0.001, now + duration)
    bodyOsc.connect(bodyGain)
    bodyGain.connect(out)
    bodyOsc.start(now)
    bodyOsc.stop(now + duration)
  }

  synthesizeRed(now, category, jitter, out) {
    const isSpace = category === 'spacebar'
    const freqMult = isSpace ? 0.8 : 1.0
    const duration = isSpace ? 0.07 : 0.045

    // Smooth linear stem collision
    const impactOsc = this.ctx.createOscillator()
    const impactGain = this.ctx.createGain()
    impactOsc.type = 'triangle'
    impactOsc.frequency.setValueAtTime(1100 * freqMult * jitter(0.03), now)
    impactGain.gain.setValueAtTime(0.5, now)
    impactGain.gain.exponentialRampToValueAtTime(0.001, now + 0.02)
    impactOsc.connect(impactGain)
    impactGain.connect(out)
    impactOsc.start(now)
    impactOsc.stop(now + 0.025)

    // PBT Keycap resonance
    const bodyOsc = this.ctx.createOscillator()
    const bodyGain = this.ctx.createGain()
    bodyOsc.type = 'sine'
    bodyOsc.frequency.setValueAtTime(520 * freqMult * jitter(0.03), now)
    bodyGain.gain.setValueAtTime(0.45, now)
    bodyGain.gain.exponentialRampToValueAtTime(0.001, now + duration)
    bodyOsc.connect(bodyGain)
    bodyGain.connect(out)
    bodyOsc.start(now)
    bodyOsc.stop(now + duration)
  }

  synthesizeThock(now, category, jitter, out) {
    const isSpace = category === 'spacebar'
    const freqMult = isSpace ? 0.8 : 1.0
    const duration = isSpace ? 0.10 : 0.07

    // Tactile thock transient pop (1800Hz)
    const popOsc = this.ctx.createOscillator()
    const popGain = this.ctx.createGain()
    popOsc.type = 'triangle'
    popOsc.frequency.setValueAtTime(1800 * freqMult * jitter(0.04), now)
    popGain.gain.setValueAtTime(0.55, now)
    popGain.gain.exponentialRampToValueAtTime(0.001, now + 0.015)
    popOsc.connect(popGain)
    popGain.connect(out)
    popOsc.start(now)
    popOsc.stop(now + 0.02)

    // Cavity acoustic resonance (620Hz, NOT 75Hz electronic drum sub)
    const cavityOsc = this.ctx.createOscillator()
    const cavityGain = this.ctx.createGain()
    cavityOsc.type = 'sine'
    cavityOsc.frequency.setValueAtTime(620 * freqMult * jitter(0.03), now)
    cavityGain.gain.setValueAtTime(0.5, now)
    cavityGain.gain.exponentialRampToValueAtTime(0.001, now + duration)
    cavityOsc.connect(cavityGain)
    cavityGain.connect(out)
    cavityOsc.start(now)
    cavityOsc.stop(now + duration)

    // Solid mechanical bottom-out thud (310Hz)
    const thudOsc = this.ctx.createOscillator()
    const thudGain = this.ctx.createGain()
    thudOsc.type = 'sine'
    thudOsc.frequency.setValueAtTime(310 * freqMult * jitter(0.03), now)
    thudGain.gain.setValueAtTime(0.45, now)
    thudGain.gain.exponentialRampToValueAtTime(0.001, now + duration)
    thudOsc.connect(thudGain)
    thudGain.connect(out)
    thudOsc.start(now)
    thudOsc.stop(now + duration)
  }

  // Thin hollow laptop membrane scissor clatter for comparison
  playLaptopMembrane(keyCode = 'KeyA') {
    this.ensureContext()
    if (!this.ctx) return
    const now = this.ctx.currentTime
    const panVal = this.getPanForKey(keyCode)
    let panner = null
    if (this.ctx.createStereoPanner) {
      panner = this.ctx.createStereoPanner()
      panner.pan.setValueAtTime(panVal, now)
      panner.connect(this.masterGain)
    }
    const out = panner || this.masterGain

    // Thin high-pass noise burst for membrane scissor switch
    if (this.noiseBuffer) {
      const noiseSource = this.ctx.createBufferSource()
      noiseSource.buffer = this.noiseBuffer
      const filter = this.ctx.createBiquadFilter()
      filter.type = 'bandpass'
      filter.frequency.setValueAtTime(2400 + (Math.random() * 200 - 100), now)
      filter.Q.setValueAtTime(2.5, now)

      const gain = this.ctx.createGain()
      gain.gain.setValueAtTime(0.28, now)
      gain.gain.exponentialRampToValueAtTime(0.001, now + 0.022)

      noiseSource.connect(filter)
      filter.connect(gain)
      gain.connect(out)
      noiseSource.start(now)
      noiseSource.stop(now + 0.025)
    }

    // Weak flat plastic tick
    const osc = this.ctx.createOscillator()
    const oscGain = this.ctx.createGain()
    osc.type = 'triangle'
    osc.frequency.setValueAtTime(850 + Math.random() * 80, now)
    oscGain.gain.setValueAtTime(0.2, now)
    oscGain.gain.exponentialRampToValueAtTime(0.001, now + 0.02)
    osc.connect(oscGain)
    oscGain.connect(out)
    osc.start(now)
    osc.stop(now + 0.022)
  }

  getWaveformData(dataArray) {
    if (!this.analyser) return
    this.analyser.getByteTimeDomainData(dataArray)
  }

  getFrequencyData(dataArray) {
    if (!this.analyser) return
    this.analyser.getByteFrequencyData(dataArray)
  }
}

export const audioEngine = new SwitchAudioEngine()
