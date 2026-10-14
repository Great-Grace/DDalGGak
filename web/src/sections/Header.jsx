import { Globe, ExternalLink } from 'lucide-react'
import { BUY_URL, LOGO_SRC } from '../constants'

export default function Header({ t, onToggleLang }) {
  return (
      <header className="sticky top-0 z-40 w-full border-b border-[#1b202e] bg-[#07080b]/90 backdrop-blur-md">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 h-14 flex items-center justify-between">
          {/* Logo & Brand */}
          <div className="flex items-center gap-2.5">
            <img src={LOGO_SRC} alt="DDalGGak" className="w-7 h-7 rounded-md" />
            <div className="flex items-baseline gap-1.5 whitespace-nowrap">
              <span className="font-extrabold text-sm text-white tracking-tight">
                {t.nav.brand}
              </span>
              <span className="hidden sm:inline text-[11px] text-slate-500 font-semibold">
                {t.nav.subBrand}
              </span>
              <span className="hidden sm:inline font-mono text-[9px] px-1.5 py-0.5 rounded bg-[#161a26] border border-[#262e42] text-slate-400">
                MK-II
              </span>
            </div>
          </div>

          {/* Desktop Nav Links */}
          <nav aria-label={t.common.navLabel} className="hidden md:flex items-center gap-6 text-sm font-medium text-slate-300">
            <a href="#desk" className="hover:text-white transition">{t.nav.desk}</a>
            <a href="#story" className="hover:text-white transition">{t.nav.story}</a>
            <a href="#specs" className="hover:text-white transition">{t.nav.specs}</a>
            <a href="#pricing" className="hover:text-white transition">{t.nav.pricing}</a>
          </nav>

          {/* Controls */}
          <div className="flex items-center gap-2.5">
            {/* Language Switch */}
            <button
              onClick={onToggleLang}
              className="flex items-center gap-1.5 px-2.5 py-1 rounded-md border border-[#202638] bg-[#10131d] hover:bg-[#181d2c] text-xs font-semibold text-slate-300 transition"
              title={t.common.langAria}
              aria-label={t.common.langAria}
            >
              <Globe className="w-3.5 h-3.5 text-blue-400" aria-hidden="true" />
              <span>{t.common.langToggle}</span>
            </button>

            {/* Direct Buy CTA */}
            <a
              href={BUY_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-1.5 px-3 py-1 rounded-md btn-cta text-xs whitespace-nowrap"
            >
              <span>{t.nav.buyNow}</span>
              <ExternalLink className="w-3 h-3" aria-hidden="true" />
            </a>
          </div>
        </div>
      </header>
  )
}
