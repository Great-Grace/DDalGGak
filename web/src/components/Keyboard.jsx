import Keycap from './Keycap'
import { DECK_ROWS } from './deskData'

export default function Keyboard({ activeKey, onPress, label }) {
  return (
    <div role="group" aria-label={label} className="kb-plate p-2 sm:p-4 rounded-xl mb-5">
      <div className="flex flex-col gap-0.5 sm:gap-1.5">
        {DECK_ROWS.map((row, i) => (
          <div key={i} className="grid" style={{ gridTemplateColumns: 'repeat(60, minmax(0, 1fr))' }}>
            {row.map((k) => (
              <Keycap key={k.code} k={k} pressed={activeKey === k.code} onPress={onPress} />
            ))}
          </div>
        ))}
      </div>
    </div>
  )
}
