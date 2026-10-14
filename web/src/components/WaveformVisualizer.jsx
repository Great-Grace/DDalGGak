import { useEffect, useRef, useState } from 'react'
import { audioEngine } from '../audio/SwitchAudioEngine'
import { prefersReducedMotion } from '../hooks/useReducedMotion'

export default function WaveformVisualizer({ currentSwitch }) {
  const canvasRef = useRef(null)
  const [vuLevel, setVuLevel] = useState({ left: 0, right: 0 })

  useEffect(() => {
    const canvas = canvasRef.current
    if (!canvas) return
    const ctx = canvas.getContext('2d')
    let animationFrameId
    const reduced = prefersReducedMotion()
    // Reduced motion: no continuous loop; animate only a short burst after user input
    let burstFrames = 0
    let running = false

    const dpr = window.devicePixelRatio || 1
    const rect = canvas.getBoundingClientRect()
    canvas.width = rect.width * dpr
    canvas.height = rect.height * dpr
    ctx.scale(dpr, dpr)

    const bufferLength = 128
    const timeData = new Uint8Array(bufferLength)
    const freqData = new Uint8Array(bufferLength)

    const switchAcoustics = {
      blue: {
        stroke: '#5b9bf5',
        glow: 'rgba(91, 155, 245, 0.65)',
        fill: 'rgba(91, 155, 245, 0.08)',
        tag: 'CLICKBAR // HIGH-PITCH SNAP'
      },
      brown: {
        stroke: '#d9894a',
        glow: 'rgba(217, 137, 74, 0.65)',
        fill: 'rgba(217, 137, 74, 0.08)',
        tag: 'TACTILE // PBT HOUSING BUMP'
      },
      red: {
        stroke: '#ef5b5b',
        glow: 'rgba(239, 91, 91, 0.65)',
        fill: 'rgba(239, 91, 91, 0.08)',
        tag: 'LINEAR // STEM BOTTOM-OUT'
      },
      thock: {
        stroke: '#8ee3a0',
        glow: 'rgba(142, 227, 160, 0.65)',
        fill: 'rgba(142, 227, 160, 0.08)',
        tag: 'CREAM // MARBLY DEEP THOCK'
      },
    }

    let phase = 0
    let smoothedPeakL = 0
    let smoothedPeakR = 0

    const render = () => {
      if (!reduced || burstFrames-- > 0) {
        animationFrameId = requestAnimationFrame(render)
      } else {
        running = false
      }
      phase += reduced ? 0 : 0.035

      const width = rect.width
      const height = rect.height

      // Fade canvas slightly for phosphor persistence trail
      ctx.fillStyle = 'rgba(7, 9, 14, 0.35)'
      ctx.fillRect(0, 0, width, height)

      // Oscilloscope reticle grid
      ctx.strokeStyle = 'rgba(255, 255, 255, 0.05)'
      ctx.lineWidth = 1
      ctx.beginPath()

      // Horizontal lines
      const hSteps = 4
      for (let i = 1; i < hSteps; i++) {
        const y = (height / hSteps) * i
        ctx.moveTo(0, y)
        ctx.lineTo(width, y)
      }

      // Vertical lines
      const vSteps = 8
      for (let i = 1; i < vSteps; i++) {
        const x = (width / vSteps) * i
        ctx.moveTo(x, 0)
        ctx.lineTo(x, height)
      }
      ctx.stroke()

      // Center crosshair axis
      ctx.strokeStyle = 'rgba(255, 255, 255, 0.12)'
      ctx.setLineDash([4, 4])
      ctx.beginPath()
      ctx.moveTo(0, height / 2)
      ctx.lineTo(width, height / 2)
      ctx.stroke()
      ctx.setLineDash([])

      const current = switchAcoustics[currentSwitch] || switchAcoustics.blue

      let hasActiveAudio = false
      let currentRMS = 0

      if (audioEngine.isInitialized) {
        audioEngine.getWaveformData(timeData)
        audioEngine.getFrequencyData(freqData)

        let sumSquares = 0
        for (let i = 0; i < bufferLength; i++) {
          const diff = Math.abs(timeData[i] - 128)
          sumSquares += diff * diff
          if (diff > 2 || freqData[i] > 12) {
            hasActiveAudio = true
          }
        }
        currentRMS = Math.min(1.0, Math.sqrt(sumSquares / bufferLength) / 64)
      }

      // Smooth VU levels with decay
      smoothedPeakL = Math.max(currentRMS, smoothedPeakL * 0.88)
      smoothedPeakR = Math.max(currentRMS * (0.85 + Math.random() * 0.15), smoothedPeakR * 0.88)

      // Frequency spectrum shadow in background
      if (hasActiveAudio) {
        const barWidth = width / 32
        for (let i = 0; i < 32; i++) {
          const val = freqData[i * 2] / 255
          const barHeight = val * (height * 0.65)
          ctx.fillStyle = current.fill
          ctx.fillRect(i * barWidth + 1, height - barHeight, barWidth - 2, barHeight)
        }
      }

      // Draw primary phosphor waveform
      ctx.lineWidth = 2.2
      ctx.strokeStyle = current.stroke
      ctx.shadowBlur = hasActiveAudio ? 18 : 6
      ctx.shadowColor = current.glow
      ctx.beginPath()

      const sliceWidth = width / bufferLength
      let x = 0

      for (let i = 0; i < bufferLength; i++) {
        let v = hasActiveAudio
          ? timeData[i] / 128.0
          : 1.0 + Math.sin(i * 0.14 + phase) * 0.035
        let y = (v * height) / 2

        if (i === 0) {
          ctx.moveTo(x, y)
        } else {
          ctx.lineTo(x, y)
        }
        x += sliceWidth
      }

      ctx.stroke()
      ctx.shadowBlur = 0

      // Update React state for VU meters throttled
      if (Math.random() < 0.25) {
        setVuLevel({
          left: Math.round(smoothedPeakL * 10),
          right: Math.round(smoothedPeakR * 10)
        })
      }
    }

    running = true
    render()

    const kick = () => {
      if (!reduced) return
      burstFrames = 45
      if (!running) {
        running = true
        render()
      }
    }
    if (reduced) {
      window.addEventListener('keydown', kick)
      window.addEventListener('pointerdown', kick)
    }

    const handleResize = () => {
      const newRect = canvas.getBoundingClientRect()
      canvas.width = newRect.width * dpr
      canvas.height = newRect.height * dpr
      ctx.scale(dpr, dpr)
    }

    window.addEventListener('resize', handleResize)
    return () => {
      cancelAnimationFrame(animationFrameId)
      window.removeEventListener('keydown', kick)
      window.removeEventListener('pointerdown', kick)
      window.removeEventListener('resize', handleResize)
    }
  }, [currentSwitch])

  return (
    <div className="relative w-full rounded-2xl overflow-hidden bg-[#07090e] border border-slate-800/90 shadow-2xl">
      {/* Studio Header Bar */}
      <div className="flex items-center justify-between px-3.5 py-2 bg-slate-950/90 border-b border-slate-800/80 text-[10px] font-mono tracking-wider">
        <div className="flex items-center gap-2 text-slate-300">
          <span className="w-2 h-2 rounded-full bg-emerald-400 motion-safe:animate-pulse" aria-hidden="true" />
          <span className="font-bold text-slate-100 whitespace-nowrap">STUDIO MONITOR</span>
          <span className="hidden sm:inline text-slate-600">//</span>
          <span className="hidden sm:inline text-slate-400 whitespace-nowrap">44.1kHz PCM</span>
        </div>

        {/* Dual VU Peak Meter Bars */}
        <div className="flex items-center gap-2">
          <div className="flex items-center gap-1 text-[9px] text-slate-500">
            <span>L</span>
            <div className="flex gap-0.5">
              {[...Array(8)].map((_, i) => (
                <div
                  key={i}
                  className={`w-1.5 h-2.5 rounded-xs transition-colors duration-75 ${
                    i < vuLevel.left
                      ? i > 6 ? 'bg-rose-500' : i > 4 ? 'bg-amber-400' : 'bg-emerald-400'
                      : 'bg-slate-800/80'
                  }`}
                />
              ))}
            </div>
          </div>

          <div className="flex items-center gap-1 text-[9px] text-slate-500">
            <span>R</span>
            <div className="flex gap-0.5">
              {[...Array(8)].map((_, i) => (
                <div
                  key={i}
                  className={`w-1.5 h-2.5 rounded-xs transition-colors duration-75 ${
                    i < vuLevel.right
                      ? i > 6 ? 'bg-rose-500' : i > 4 ? 'bg-amber-400' : 'bg-emerald-400'
                      : 'bg-slate-800/80'
                  }`}
                />
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* CRT Canvas Area with scanlines */}
      <div className="relative h-28 sm:h-36 w-full">
        <canvas ref={canvasRef} className="w-full h-full block" aria-hidden="true" />
        <div className="absolute inset-0 crt-scanlines pointer-events-none opacity-40" />

        {/* Technical Corner Markers */}
        <div className="absolute bottom-2 left-3 pointer-events-none text-[9px] font-mono text-slate-500">
          SW_PROFILE // {currentSwitch.toUpperCase()}
        </div>
        <div className="absolute bottom-2 right-3 pointer-events-none text-[9px] font-mono text-slate-500">
          LATENCY // 0.8MS (SUB-PERCEPTUAL)
        </div>
      </div>
    </div>
  )
}
