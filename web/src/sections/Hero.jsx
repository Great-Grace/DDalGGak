import { ArrowRight, ShieldAlert } from 'lucide-react'
import MechanicalDesk from '../components/MechanicalDesk'
import { BUY_URL } from '../constants'

export default function Hero({ t, onOpenGuide }) {
  return (
        <section id="desk" className="pt-16 pb-14 px-4 sm:px-6 max-w-6xl mx-auto text-center">
          {/* Header Status Tag */}
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#111420] border border-[#20273a] font-mono text-[11px] text-blue-400 mb-6">
            <span className="w-2 h-2 rounded-full bg-emerald-400 motion-safe:animate-pulse" aria-hidden="true" />
            <span>{t.hero.badge}</span>
          </div>

          {/* Main Title: Bold & Direct */}
          <h1 className="text-4xl sm:text-6xl lg:text-7xl font-extrabold tracking-tight leading-[1.08] text-white max-w-4xl mx-auto">
            <span className="block text-slate-300">{t.hero.titleLine1}</span>
            <span className="block mt-1 bg-gradient-to-r from-white via-slate-100 to-slate-400 bg-clip-text text-transparent">
              {t.hero.titleLine2}
            </span>
          </h1>

          <p className="mt-5 text-sm sm:text-base text-slate-400 max-w-2xl mx-auto leading-relaxed">
            {t.hero.subtitle}
          </p>

          {/* Hero CTAs */}
          <div className="mt-7 mb-10 flex flex-col sm:flex-row items-center justify-center gap-3">
            <a
              href={BUY_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="w-full sm:w-auto px-7 py-3 rounded-xl bg-blue-600 hover:bg-blue-500 text-white font-mono font-bold text-xs uppercase tracking-wider transition shadow-lg flex items-center justify-center gap-2 group"
            >
              <span>{t.hero.ctaPrimary}</span>
              <ArrowRight className="w-3.5 h-3.5 group-hover:translate-x-0.5 transition" />
            </a>

            <button
              onClick={onOpenGuide}
              className="w-full sm:w-auto px-5 py-3 rounded-xl bg-[#111420] hover:bg-[#181d2c] border border-[#202638] text-slate-300 font-mono text-xs uppercase tracking-wider transition flex items-center justify-center gap-1.5"
            >
              <ShieldAlert className="w-3.5 h-3.5 text-amber-400" />
              <span>{t.common.guideBtn}</span>
            </button>
          </div>

          <p className="text-[11px] font-mono text-slate-500 mb-6">
            {t.hero.hint}
          </p>

          {/* The Live Interactive Desk Workstation */}
          <MechanicalDesk t={t} />
        </section>
  )
}
