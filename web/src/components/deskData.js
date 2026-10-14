export const SWITCH_PRESETS = [
  {
    id: 'thock',
    name: 'NK CREAM',
    sub: '70g LUBED THOCK',
    color: 'border-purple-500/70 text-purple-300 bg-purple-950/40 shadow-purple-950/40'
  },
  {
    id: 'blue',
    name: 'BOX WHITE',
    sub: '50g CLICKBAR',
    color: 'border-sky-500/70 text-sky-300 bg-sky-950/40 shadow-sky-950/40'
  },
  {
    id: 'brown',
    name: 'MX BROWN',
    sub: '55g TACTILE',
    color: 'border-amber-500/70 text-amber-300 bg-amber-950/40 shadow-amber-950/40'
  },
  {
    id: 'red',
    name: 'MX RED',
    sub: '45g LINEAR',
    color: 'border-rose-500/70 text-rose-300 bg-rose-950/40 shadow-rose-950/40'
  },
  {
    id: 'laptop',
    name: 'LAPTOP',
    sub: 'FLAT MEMBRANE',
    color: 'border-slate-500/70 text-slate-300 bg-slate-900 shadow-slate-900'
  }
]

// 65% Sculpted Mechanical Keyboard Matrix
export const DECK_ROWS = [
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
    { name: '-', label: 'Minus', code: 'Minus', w: 'w-8 sm:w-9' },
    { name: '=', label: 'Equal', code: 'Equal', w: 'w-8 sm:w-9' },
    { name: '⌫ DEL', label: 'Backspace', code: 'Backspace', w: 'w-14 sm:w-16', type: 'mod' }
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
    { name: '[', label: 'Left bracket', code: 'BracketLeft', w: 'w-8 sm:w-9' },
    { name: ']', label: 'Right bracket', code: 'BracketRight', w: 'w-8 sm:w-9' },
    { name: '\\', label: 'Backslash', code: 'Backslash', w: 'w-10 sm:w-11', type: 'mod' }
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
    { name: ';', label: 'Semicolon', code: 'Semicolon', w: 'w-8 sm:w-9' },
    { name: '\'', label: 'Quote', code: 'Quote', w: 'w-8 sm:w-9' },
    { name: '↵ RETURN', label: 'Return', code: 'Enter', w: 'w-16 sm:w-20', type: 'accent' }
  ],
  [
    { name: '⇧ SHIFT', label: 'Left Shift', code: 'ShiftLeft', w: 'w-16 sm:w-20', type: 'mod' },
    { name: 'Z', code: 'KeyZ', w: 'w-8 sm:w-9' },
    { name: 'X', code: 'KeyX', w: 'w-8 sm:w-9' },
    { name: 'C', code: 'KeyC', w: 'w-8 sm:w-9' },
    { name: 'V', code: 'KeyV', w: 'w-8 sm:w-9' },
    { name: 'B', code: 'KeyB', w: 'w-8 sm:w-9' },
    { name: 'N', code: 'KeyN', w: 'w-8 sm:w-9' },
    { name: 'M', code: 'KeyM', w: 'w-8 sm:w-9' },
    { name: ',', label: 'Comma', code: 'Comma', w: 'w-8 sm:w-9' },
    { name: '.', label: 'Period', code: 'Period', w: 'w-8 sm:w-9' },
    { name: '/', label: 'Slash', code: 'Slash', w: 'w-8 sm:w-9' },
    { name: '▲', label: 'Arrow up', code: 'ArrowUp', w: 'w-8 sm:w-9', type: 'mod' },
    { name: 'SHIFT', label: 'Right Shift', code: 'ShiftRight', w: 'w-12 sm:w-14', type: 'mod' }
  ],
  [
    { name: 'CTRL', code: 'ControlLeft', w: 'w-10 sm:w-11', type: 'mod' },
    { name: 'OPT', code: 'AltLeft', w: 'w-10 sm:w-11', type: 'mod' },
    { name: '⌘ CMD', label: 'Command', code: 'MetaLeft', w: 'w-12 sm:w-14', type: 'mod' },
    { name: 'DDALGGAK // STABILIZED SPACEBAR', label: 'Space bar', code: 'Space', w: 'w-44 sm:w-72', type: 'space' },
    { name: '⌘ CMD', label: 'Command', code: 'MetaRight', w: 'w-12 sm:w-14', type: 'mod' },
    { name: '◀', label: 'Arrow left', code: 'ArrowLeft', w: 'w-8 sm:w-9', type: 'mod' },
    { name: '▼', label: 'Arrow down', code: 'ArrowDown', w: 'w-8 sm:w-9', type: 'mod' },
    { name: '▶', label: 'Arrow right', code: 'ArrowRight', w: 'w-8 sm:w-9', type: 'mod' }
  ]
]
