import { ArrowRight, Check } from 'lucide-react'
import { BUY_URL } from '../constants'

export default function Pricing({ t }) {
  return (
        <section id="pricing" className="py-20 border-t border-[#1b202e] bg-[#090b12]/70 px-4 sm:px-6">
          <div className="max-w-3xl mx-auto">
            <div className="text-center mb-10">
              <span className="font-mono text-xs font-bold tracking-widest text-emerald-400 uppercase">
                {t.pricing.tag}
              </span>
              <h2 className="mt-1 text-3xl sm:text-4xl font-extrabold text-white tracking-tight">
                {t.pricing.title}
              </h2>
              <p className="mt-2 text-xs sm:text-sm text-slate-400">
                {t.pricing.subtitle}
              </p>
            </div>

            {/* Aluminum Metal Pass Card */}
            <div className="relative rounded-2xl p-6 sm:p-9 bg-[#0d1018] border border-[#2a3246] shadow-2xl">
              {/* Pass Serial Bar */}
              <div className="flex items-center justify-between pb-5 border-b border-[#1b202e] font-mono text-xs text-slate-500">
                <div className="flex items-center gap-2">
                  <span className="w-2 h-2 rounded-full bg-emerald-400" />
                  <span>SN: DD-MK2-2026-LIFETIME</span>
                </div>
                <span className="px-2 py-0.5 rounded bg-blue-500/10 border border-blue-500/30 text-blue-400 text-[10px] font-bold">
                  {t.pricing.badge}
                </span>
              </div>

              {/* Price & Primary Action */}
              <div className="flex flex-col sm:flex-row items-center justify-between gap-6 py-7 border-b border-[#1b202e]">
                <div>
                  <span className="text-[11px] font-mono uppercase tracking-widest text-slate-500">
                    ONE-TIME LIFETIME ACCESS
                  </span>
                  <div className="flex items-baseline gap-2 mt-1">
                    <span className="text-5xl sm:text-6xl font-black font-mono text-white">
                      {t.pricing.price}
                    </span>
                    <span className="text-xs font-mono text-slate-400">
                      / {t.pricing.period}
                    </span>
                  </div>
                </div>

                <a
                  href={BUY_URL}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="w-full sm:w-auto px-8 py-3.5 rounded-xl bg-blue-600 hover:bg-blue-500 text-white font-mono font-bold text-xs uppercase tracking-wider transition shadow-lg flex items-center justify-center gap-2 group"
                >
                  <span>{t.pricing.cta}</span>
                  <ArrowRight className="w-3.5 h-3.5 group-hover:translate-x-1 transition" />
                </a>
              </div>

              {/* Clean Feature Bullets */}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-6 font-mono text-xs">
                {t.pricing.features.map((feat, idx) => (
                  <div key={idx} className="flex items-start gap-2.5 text-slate-300">
                    <Check className="w-4 h-4 text-emerald-400 flex-shrink-0 mt-0.5" />
                    <span>{feat}</span>
                  </div>
                ))}
              </div>

              {/* Note & Security Guarantee */}
              <div className="mt-7 pt-5 border-t border-[#1b202e] font-mono flex flex-col sm:flex-row items-center justify-between text-[11px] text-slate-400 gap-2">
                <span>{t.pricing.note}</span>
                <span className="text-emerald-400">{t.pricing.guarantee}</span>
              </div>
            </div>
          </div>
        </section>
  )
}
