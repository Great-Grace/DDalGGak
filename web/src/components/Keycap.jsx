import { memo } from 'react'

// Two-layer keycap: outer button = side wall, inner span = top face (moves on press).
function Keycap({ k, pressed, onPress }) {
  const [head, ...rest] = k.name.split(' ')
  const compact = k.type !== 'space' && rest.length > 0
  const tone = k.type === 'accent' ? 'kc-accent' : k.type === 'mod' ? 'kc-mod' : ''
  return (
    <div className="px-[1.5px] sm:px-[3px]" style={{ gridColumn: `span ${Math.round(k.u * 4)}` }}>
      <button
        type="button"
        onClick={() => onPress(k.code)}
        aria-label={k.label || k.name}
        className={`kc w-full h-9 sm:h-11 ${tone} ${pressed ? 'kc-pressed' : ''}`}
      >
        <span className="kc-top">
          <span className="kc-legend" aria-hidden="true">
            {k.type === 'space' ? (
              <>
                <span className="sm:hidden">SPACE</span>
                <span className="hidden sm:inline">{k.name}</span>
              </>
            ) : compact ? (
              <>
                {head}
                <span className="hidden sm:inline">{' ' + rest.join(' ')}</span>
              </>
            ) : (
              k.name
            )}
          </span>
        </span>
      </button>
    </div>
  )
}

export default memo(Keycap)
