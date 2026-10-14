// accent: "r g b" triplet used as CSS var --accent (matches the macOS app's switch colors)
export const SWITCH_PRESETS = [
  { id: 'thock', name: 'NK CREAM', sub: '70g LUBED THOCK', accent: '142 227 160' },
  { id: 'blue', name: 'BOX WHITE', sub: '50g CLICKBAR', accent: '91 155 245' },
  { id: 'brown', name: 'MX BROWN', sub: '55g TACTILE', accent: '217 137 74' },
  { id: 'red', name: 'MX RED', sub: '45g LINEAR', accent: '239 91 91' },
  { id: 'laptop', name: 'LAPTOP', sub: 'FLAT MEMBRANE', accent: '148 163 184' }
]

// Key: [name, code, width in key units (1u = standard key), type, aria label]
const K = (name, code, u = 1, type, label) => ({ name, code, u, type, label })
const letters = (str) => str.split('').map((c) => K(c, `Key${c}`))
const digits = '1234567890'.split('').map((c) => K(c, `Digit${c}`))

// 65% layout. Every row sums to 15u so the grid stays aligned at any width.
export const DECK_ROWS = [
  [K('ESC', 'Escape', 1.25, 'accent'), ...digits, K('-', 'Minus', 1, '', 'Minus'), K('=', 'Equal', 1, '', 'Equal'), K('⌫ DEL', 'Backspace', 1.75, 'mod', 'Backspace')],
  [K('TAB', 'Tab', 1.5, 'mod'), ...letters('QWERTYUIOP'), K('[', 'BracketLeft', 1, '', 'Left bracket'), K(']', 'BracketRight', 1, '', 'Right bracket'), K('\\', 'Backslash', 1.5, 'mod', 'Backslash')],
  [K('CAPS', 'CapsLock', 1.75, 'mod'), ...letters('ASDFGHJKL'), K(';', 'Semicolon', 1, '', 'Semicolon'), K("'", 'Quote', 1, '', 'Quote'), K('↵ RETURN', 'Enter', 2.25, 'accent', 'Return')],
  [K('⇧ SHIFT', 'ShiftLeft', 2.25, 'mod', 'Left Shift'), ...letters('ZXCVBNM'), K(',', 'Comma', 1, '', 'Comma'), K('.', 'Period', 1, '', 'Period'), K('/', 'Slash', 1, '', 'Slash'), K('▲', 'ArrowUp', 1, 'mod', 'Arrow up'), K('SHIFT', 'ShiftRight', 1.75, 'mod', 'Right Shift')],
  [K('CTRL', 'ControlLeft', 1.25, 'mod'), K('OPT', 'AltLeft', 1.25, 'mod'), K('⌘ CMD', 'MetaLeft', 1.25, 'mod', 'Command'), K('DDALGGAK // STABILIZED SPACEBAR', 'Space', 7, 'space', 'Space bar'), K('⌘ CMD', 'MetaRight', 1.25, 'mod', 'Command'), K('◀', 'ArrowLeft', 1, 'mod', 'Arrow left'), K('▼', 'ArrowDown', 1, 'mod', 'Arrow down'), K('▶', 'ArrowRight', 1, 'mod', 'Arrow right')]
]
