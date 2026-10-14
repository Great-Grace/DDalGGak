import React, { useState, useEffect, useRef } from 'react'
import { audioEngine } from '../audio/SwitchAudioEngine'
import WaveformVisualizer from './WaveformVisualizer'
import { Terminal, RotateCcw, Volume2, ShieldCheck, Zap } from 'lucide-react'

const SWITCH_PRESETS = [
  {
    id: 'thock',
    name: 'NK CREAM',
    sub: '70g LUBED THOCK',
    tag: '조약돌 폼떡',
    color: 'border-purple-500/70 text-purple-300 bg-purple-950/40 shadow-purple-950/40'
  },
  {
    id: 'blue',
    name: 'BOX WHITE',
    sub: '50g CLICKBAR',
    tag: '크리스피 클릭',
    color: 'border-sky-500/70 text-sky-300 bg-sky-950/40 shadow-sky-950/40'
  },
  {
    id: 'brown',
    name: 'MX BROWN',
    sub: '55g TACTILE',
    tag: '클래식 넌클릭',
    color: 'border-amber-500/70 text-amber-300 bg-amber-950/40 shadow-amber-950/40'
  },
  {
    id: 'red',
    name: 'MX RED',
    sub: '45g LINEAR',
    tag: '리니어 바닥타',
    color: 'border-rose-500/70 text-rose-300 bg-rose-950/40 shadow-rose-950/40'
  },
  {
    id: 'laptop',
    name: 'LAPTOP',
    sub: 'FLAT MEMBRANE',
    tag: '비교용 깡통',
    color: 'border-slate-500/70 text-slate-300 bg-slate-900 shadow-slate-900'
  }
]

// 65% Sculpted Mechanical Keyboard Matrix
const DECK_ROWS = [
  [
    { name: 'ESC', code: 'Escape', w: 'w-10 sm:w-11', type: 'accent' },
    { name: '1', code: 'Digit1', w: 'w-8 sm:w-9' },
    { name: '2', code: 'Digit2', w: 'w-8 sm:w-9' },
    { name: '3', code: 'Digit3', w: 'w-8 sm:w-9' },
    { name: '4', code: 'Digit4', w: 'w-8 sm:w-9' },
    { name: '5', code: 'Digit5', w: 'w-8 sm:w-9' },
    { name: '6', code: 'Digit6', w: 'w-8 sm:w-9' },
    { name: '7', code: 'Digit7', w: 'w-8 sm:w-9' },
    { name: '8', code: 'Digit8', w: 'w-8 sm:w-9' },
    { name: '9', code: 'Digit9', w: 'w-8 sm:w-9' },
    { name: '0', code: 'Digit0', w: 'w-8 sm:w-9' },
    { name: '-', code: 'Minus', w: 'w-8 sm:w-9' },
    { name: '=', code: 'Equal', w: 'w-8 sm:w-9' },
    { name: '⌫ DEL', code: 'Backspace', w: 'w-14 sm:w-16', type: 'mod' }
  ],
  [
    { name: 'TAB', code: 'Tab', w: 'w-12 sm:w-13', type: 'mod' },
    { name: 'Q', code: 'KeyQ', w: 'w-8 sm:w-9' },
    { name: 'W', code: 'KeyW', w: 'w-8 sm:w-9' },
    { name: 'E', code: 'KeyE', w: 'w-8 sm:w-9' },
    { name: 'R', code: 'KeyR', w: 'w-8 sm:w-9' },
    { name: 'T', code: 'KeyT', w: 'w-8 sm:w-9' },
    { name: 'Y', code: 'KeyY', w: 'w-8 sm:w-9' },
    { name: 'U', code: 'KeyU', w: 'w-8 sm:w-9' },
    { name: 'I', code: 'KeyI', w: 'w-8 sm:w-9' },
    { name: 'O', code: 'KeyO', w: 'w-8 sm:w-9' },
    { name: 'P', code: 'KeyP', w: 'w-8 sm:w-9' },
    { name: '[', code: 'BracketLeft', w: 'w-8 sm:w-9' },
    { name: ']', code: 'BracketRight', w: 'w-8 sm:w-9' },
    { name: '\\', code: 'Backslash', w: 'w-10 sm:w-11', type: 'mod' }
  ],
  [
    { name: 'CAPS', code: 'CapsLock', w: 'w-14 sm:w-16', type: 'mod' },
    { name: 'A', code: 'KeyA', w: 'w-8 sm:w-9' },
    { name: 'S', code: 'KeyS', w: 'w-8 sm:w-9' },
    { name: 'D', code: 'KeyD', w: 'w-8 sm:w-9' },
    { name: 'F', code: 'KeyF', w: 'w-8 sm:w-9' },
    { name: 'G', code: 'KeyG', w: 'w-8 sm:w-9' },
    { name: 'H', code: 'KeyH', w: 'w-8 sm:w-9' },
    { name: 'J', code: 'KeyJ', w: 'w-8 sm:w-9' },
    { name: 'K', code: 'KeyK', w: 'w-8 sm:w-9' },
    { name: 'L', code: 'KeyL', w: 'w-8 sm:w-9' },
    { name: ';', code: 'Semicolon', w: 'w-8 sm:w-9' },
    { name: '\'', code: 'Quote', w: 'w-8 sm:w-9' },
    { name: '↵ RETURN', code: 'Enter', w: 'w-16 sm:w-20', type: 'accent' }
  ],
  [
    { name: '⇧ SHIFT', code: 'ShiftLeft', w: 'w-16 sm:w-20', type: 'mod' },
    { name: 'Z', code: 'KeyZ', w: 'w-8 sm:w-9' },
    { name: 'X', code: 'KeyX', w: 'w-8 sm:w-9' },
    { name: 'C', code: 'KeyC', w: 'w-8 sm:w-9' },
    { name: 'V', code: 'KeyV', w: 'w-8 sm:w-9' },
    { name: 'B', code: 'KeyB', w: 'w-8 sm:w-9' },
    { name: 'N', code: 'KeyN', w: 'w-8 sm:w-9' },
    { name: 'M', code: 'KeyM', w: 'w-8 sm:w-9' },
    { name: ',', code: 'Comma', w: 'w-8 sm:w-9' },
    { name: '.', code: 'Period', w: 'w-8 sm:w-9' },
    { name: '/', code: 'Slash', w: 'w-8 sm:w-9' },
    { name: '▲', code: 'ArrowUp', w: 'w-8 sm:w-9', type: 'mod' },
    { name: 'SHIFT', code: 'ShiftRight', w: 'w-12 sm:w-14', type: 'mod' }
  ],
  [
    { name: 'CTRL', code: 'ControlLeft', w: 'w-10 sm:w-11', type: 'mod' },
    { name: 'OPT', code: 'AltLeft', w: 'w-10 sm:w-11', type: 'mod' },
    { name: '⌘ CMD', code: 'MetaLeft', w: 'w-12 sm:w-14', type: 'mod' },
    { name: 'DDALGGAK // STABILIZED SPACEBAR', code: 'Space', w: 'w-44 sm:w-72', type: 'space' },
    { name: '⌘ CMD', code: 'MetaRight', w: 'w-12 sm:w-14', type: 'mod' },
    { name: '◀', code: 'ArrowLeft', w: 'w-8 sm:w-9', type: 'mod' },
    { name: '▼', code: 'ArrowDown', w: 'w-8 sm:w-9', type: 'mod' },
    { name: '▶', code: 'ArrowRight', w: 'w-8 sm:w-9', type: 'mod' }
  ]
]

export default function MechanicalDesk({ t }) {
  const [selectedSwitch, setSelectedSwitch] = useState('thock')
  const [inputText, setInputText] = useState('')
  const [keystrokes, setKeystrokes] = useState(0)
  const [wpm, setWpm] = useState(0)
  const [activeKey, setActiveKey] = useState(null)
  const startTimeRef = useRef(null)
  const timerRef = useRef(null)

  const handleSelectSwitch = (id) => {
    setSelectedSwitch(id)
    if (id === 'laptop') {
      audioEngine.playLaptopMembrane('Space')
    } else {
      audioEngine.play(id, 'Space')
    }
  }

  const playKey = (code) => {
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
  }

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

      playKey(e.code)
    }

    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [selectedSwitch])

  const handleReset = () => {
    setInputText('')
    setKeystrokes(0)
    setWpm(0)
    startTimeRef.current = null
  }

  return (
    <div className="w-full max-w-5xl mx-auto rounded-2xl bg-[#0c0e16] border border-[#23293a] shadow-2xl relative p-4 sm:p-7 select-none font-sans">
      {/* 4 CNC Hex Bolts in Corners */}
      <div className="absolute top-3 left-3 hex-bolt" />
      <div className="absolute top-3 right-3 hex-bolt" />
      <div className="absolute bottom-3 left-3 hex-bolt" />
      <div className="absolute bottom-3 right-3 hex-bolt" />

      {/* Top Hardware Faceplate */}
      <div className="flex flex-wrap items-center justify-between pb-4 mb-5 border-b border-[#1c2233] gap-3">
        <div className="flex items-center gap-3">
          <div className="w-2.5 h-2.5 rounded-full bg-emerald-400 shadow-sm shadow-emerald-500/50 animate-pulse" />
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
        <div className="flex items-center gap-3 font-mono text-xs">
          <div className="px-2.5 py-1 rounded bg-[#131622] border border-[#242b3e] text-slate-300">
            <span className="text-slate-500 mr-1.5">{t.desk.statWpm}:</span>
            <span className="font-bold text-sky-400">{wpm}</span>
          </div>
          <div className="px-2.5 py-1 rounded bg-[#131622] border border-[#242b3e] text-slate-300">
            <span className="text-slate-500 mr-1.5">{t.desk.statStrokes}:</span>
            <span className="font-bold text-slate-100">{keystrokes}</span>
          </div>
          <div className="hidden sm:flex items-center gap-1.5 px-2.5 py-1 rounded bg-emerald-950/40 border border-emerald-500/30 text-emerald-400">
            <Zap className="w-3 h-3" />
            <span>{t.desk.activeEngine}</span>
          </div>
        </div>
      </div>

      {/* Switch Selector Module Strip */}
      <div className="mb-5">
        <div className="flex items-center justify-between text-[11px] font-mono text-slate-400 mb-2 px-1">
          <span>{t.desk.switchModuleLabel}</span>
          <span className="text-slate-500">{t.desk.repeatBlocked}</span>
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-5 gap-2">
          {SWITCH_PRESETS.map((sw) => {
            const isSelected = selectedSwitch === sw.id
            return (
              <button
                key={sw.id}
                onClick={() => handleSelectSwitch(sw.id)}
                className={`flex flex-col p-2.5 rounded-xl border text-left transition-all ${
                  isSelected
                    ? `${sw.color} ring-1 ring-white/10 scale-[1.02]`
                    : 'border-[#1e2436] bg-[#111420] text-slate-400 hover:border-slate-600 hover:text-slate-200'
                }`}
              >
                <div className="flex items-center justify-between w-full">
                  <span className="font-mono font-bold text-xs text-white tracking-tight">
                    {sw.name}
                  </span>
                  <div className={`w-1.5 h-1.5 rounded-full ${isSelected ? 'bg-emerald-400 shadow-sm shadow-emerald-400' : 'bg-slate-700'}`} />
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

      {/* The 65% Sculpted Mechanical Deck */}
      <div className="p-3 sm:p-4 rounded-xl bg-[#090b12] border border-[#1b202e] shadow-inner overflow-x-auto mb-5">
        <div className="flex flex-col gap-1.5 min-w-[580px] items-center justify-center">
          {DECK_ROWS.map((row, rIdx) => (
            <div key={rIdx} className="flex gap-1.5 justify-center w-full">
              {row.map((k) => {
                const isPressed = activeKey === k.code
                let keyColor = 'text-slate-200'
                if (k.type === 'accent') keyColor = 'text-amber-300'
                if (k.type === 'mod') keyColor = 'text-slate-400'

                return (
                  <button
                    key={k.code}
                    onClick={() => playKey(k.code)}
                    className={`h-9 sm:h-10 ${k.w} rounded font-mono text-[11px] font-semibold flex items-center justify-center select-none keycap-3d ${keyColor} ${
                      isPressed ? 'keycap-3d-active ring-1 ring-white/30' : ''
                    }`}
                  >
                    {k.name}
                  </button>
                )
              })}
            </div>
          ))}
        </div>
      </div>

      {/* Interactive Typing Test Line */}
      <div className="flex items-center gap-2 pt-2">
        <div className="relative flex-grow">
          <input
            type="text"
            value={inputText}
            onChange={(e) => setInputText(e.target.value)}
            placeholder={t.desk.typingPrompt}
            className="w-full py-2.5 px-3.5 rounded-xl bg-[#111420] border border-[#212738] text-slate-100 placeholder:text-slate-600 font-mono text-xs focus:outline-none focus:border-blue-500 transition"
          />
        </div>
        <button
          onClick={handleReset}
          className="p-2.5 rounded-xl bg-[#131622] hover:bg-[#1a1f30] border border-[#212738] text-slate-400 hover:text-white transition"
          title="Reset"
        >
          <RotateCcw className="w-4 h-4" />
        </button>
      </div>
    </div>
  )
}
