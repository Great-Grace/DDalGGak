import { Globe } from 'lucide-react'
import { LANGUAGES } from '../i18n/languages'

// Native <select>: keyboard and screen-reader support for free, and it works the same in RTL.
export default function LanguageSelect({ lang, onChange, label }) {
  return (
    <label className="relative flex items-center gap-1.5 ps-2.5 pe-2 py-1 rounded-md border border-[#202638] bg-[#10131d] hover:bg-[#181d2c] text-xs font-semibold text-slate-300 transition">
      <Globe className="w-3.5 h-3.5 text-blue-400" aria-hidden="true" />
      <span className="sr-only">{label}</span>
      <select
        value={lang}
        onChange={(event) => onChange(event.target.value)}
        className="bg-transparent text-slate-200 outline-none cursor-pointer"
      >
        {LANGUAGES.map((l) => (
          <option key={l.code} value={l.code} lang={l.code} className="bg-[#10131d]">
            {l.label}
          </option>
        ))}
      </select>
    </label>
  )
}
