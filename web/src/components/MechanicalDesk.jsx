import { useState, useEffect, useRef, useCallback } from 'react'
import { audioEngine } from '../audio/SwitchAudioEngine'
import WaveformVisualizer from './WaveformVisualizer'
import { RotateCcw, Zap } from 'lucide-react'
import Keyboard from './Keyboard'
import { SWITCH_PRESETS } from './deskData'

export default function MechanicalDesk({ t }) {
  const [selectedSwitch, setSelectedSwitch] = useState('thock')
  const [inputText, setInputText] = useState('')
  const [keystrokes, setKeystrokes] = useState(0)
  const [wpm, setWpm] = useState(0)
  const [activeKey, setActiveKey] = useState(null)
  const startTimeRef = useRef(null)
  const timerRef = useRef(null)

  const accent = SWITCH_PRESETS.find((p) => p.id === selectedSwitch).accent

  const handleSelectSwitch = (id) => {
    setSelectedSwitch(id)
    if (id === 'laptop') {
      audioEngine.playLaptopMembrane('Space')
    } else {
      audioEngine.play(id, 'Space')
    }
  }

  const playKey = useCallback((code) => {
    if (selectedSwitch === 'laptop') {
      audioEngine.playLaptopMembrane(code)
    } else {
      audioEngine.play(selectedSwitch, code)
    }

    setActiveKey(code)
    setTimeout(() => setActiveKey(null), 100)

    setKeystrokes(prev => {
      const next = prev + 1
      if (!startTimeRef.current) {
        startTimeRef.current = Date.now()
      }
      return next
    })
  }, [selectedSwitch])

  // WPM meter
  useEffect(() => {
    timerRef.current = setInterval(() => {
      if (!startTimeRef.current || keystrokes === 0) return
      const elapsedMin = (Date.now() - startTimeRef.current) / 60000
      if (elapsedMin > 0.04) {
        const words = keystrokes / 5
        setWpm(Math.round(words / elapsedMin))
      }
    }, 1000)

    return () => clearInterval(timerRef.current)
  }, [keystrokes])

  // Global Keydown Handler (with e.repeat suppression)
  useEffect(() => {
    const onKeyDown = (e) => {
      if (e.metaKey || e.ctrlKey || e.altKey) return
      if (e.repeat) return
      // A focused virtual key/switch button plays via its own click on Enter/Space
      if (e.target instanceof HTMLButtonElement && (e.code === 'Enter' || e.code === 'Space')) return

      playKey(e.code)
    }

    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [playKey])

  const handleReset = () => {
    setInputText('')
    setKeystrokes(0)
    setWpm(0)
    startTimeRef.current = null
  }

  return (
    <div
      dir="ltr"
      className="desk-chassis w-full max-w-5xl mx-auto rounded-2xl relative p-5 pt-7 sm:p-9 select-none font-sans text-left"
      style={{ '--accent': accent }}
    >
      {/* 4 corner screws */}
      <div className="absolute top-3.5 left-3.5 hex-bolt" aria-hidden="true" />
      <div className="absolute top-3.5 right-3.5 hex-bolt" aria-hidden="true" />
      <div className="absolute bottom-3.5 left-3.5 hex-bolt" aria-hidden="true" />
      <div className="absolute bottom-3.5 right-3.5 hex-bolt" aria-hidden="true" />

      {/* Top Hardware Faceplate */}
      <div className="flex flex-wrap items-center justify-between pb-4 mb-5 border-b border-white/[0.06] gap-3">
        <div className="flex items-center gap-3">
          <div className="desk-led motion-safe:animate-pulse" aria-hidden="true" />
          <div>
            <div className="font-mono text-xs font-bold text-slate-200 tracking-wider">
              {t.desk.chassisTitle}
            </div>
            <div className="font-mono text-[10px] text-slate-500">
              {t.desk.serial}
            </div>
          </div>
        </div>

        {/* Live Counters */}
        <div className="flex items-center gap-3 text-xs">
          <div className="px-2.5 py-1 rounded bg-black/30 border border-white/10 text-slate-300">
            <span className="text-slate-500 mr-1.5">{t.desk.statWpm}:</span>
            <span className="font-bold font-mono desk-accent-text">{wpm}</span>
          </div>
          <div className="px-2.5 py-1 rounded bg-black/30 border border-white/10 text-slate-300">
            <span className="text-slate-500 mr-1.5">{t.desk.statStrokes}:</span>
            <span className="font-bold font-mono text-slate-100">{keystrokes}</span>
          </div>
          <div className="hidden sm:flex items-center gap-1.5 px-2.5 py-1 rounded desk-chip desk-accent-text">
            <Zap className="w-3 h-3" aria-hidden="true" />
            <span>{t.desk.activeEngine}</span>
          </div>
        </div>
      </div>

      {/* Switch Selector Module Strip */}
      <div className="mb-5">
        <div className="flex items-center justify-between text-xs text-slate-400 mb-2 px-1">
          <span>{t.desk.switchModuleLabel}</span>
          <span className="text-slate-500">{t.desk.repeatBlocked}</span>
        </div>

        <div role="group" aria-label={t.common.switchGroupLabel} className="grid grid-cols-2 sm:grid-cols-5 gap-2">
          {SWITCH_PRESETS.map((sw) => {
            const isSelected = selectedSwitch === sw.id
            return (
              <button
                key={sw.id}
                onClick={() => handleSelectSwitch(sw.id)}
                aria-pressed={isSelected}
                className={`sw-card last:col-span-2 sm:last:col-span-1 flex flex-col p-2.5 rounded-xl border text-left transition-all ${
                  isSelected ? 'sw-card-on text-white' : 'border-white/[0.07] bg-white/[0.03] text-slate-400 hover:border-white/20 hover:text-slate-200'
                }`}
                style={{ '--accent': sw.accent }}
              >
                <div className="flex items-center justify-between w-full">
                  <span className="font-mono font-bold text-xs text-white tracking-tight">
                    {sw.name}
                  </span>
                  <div className={`sw-dot ${isSelected ? 'sw-dot-on' : ''}`} aria-hidden="true" />
                </div>
                <span className="font-mono text-[10px] text-slate-400 mt-0.5 leading-tight">
                  {sw.sub}
                </span>
              </button>
            )
          })}
        </div>
      </div>

      {/* Embedded Studio Oscilloscope & Reticle */}
      <div className="mb-5">
        <WaveformVisualizer currentSwitch={selectedSwitch === 'laptop' ? 'blue' : selectedSwitch} />
      </div>

      <Keyboard activeKey={activeKey} onPress={playKey} label={t.common.keyboardLabel} />

      {/* Interactive Typing Test Line */}
      <div className="flex items-center gap-2 pt-2">
        <div className="relative grow">
          <input
            type="text"
            value={inputText}
            onChange={(e) => setInputText(e.target.value)}
            placeholder={t.desk.typingPrompt}
            aria-label={t.desk.typingPrompt}
            className="w-full py-2.5 px-3.5 rounded-xl bg-black/30 border border-white/10 text-slate-100 placeholder:text-slate-500 text-xs sm:text-sm focus:outline-none focus:border-blue-500 transition"
          />
        </div>
        <button
          onClick={handleReset}
          className="p-2.5 rounded-xl bg-white/[0.04] hover:bg-white/[0.08] border border-white/10 text-slate-400 hover:text-white transition"
          type="button"
          title={t.common.resetLabel}
          aria-label={t.common.resetLabel}
        >
          <RotateCcw className="w-4 h-4" aria-hidden="true" />
        </button>
      </div>
    </div>
  )
}
