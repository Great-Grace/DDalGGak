import { HelpCircle, ChevronDown } from 'lucide-react'
import { SUPPORT_EMAIL } from '../constants'

export default function Faq({ t }) {
  return (
    <section className="py-20 border-t border-white/[0.06] px-4 sm:px-6">
      <div className="max-w-3xl mx-auto">
        <div className="text-center mb-8">
          <span className="font-mono text-xs font-bold tracking-widest text-slate-400 uppercase">{t.faq.tag}</span>
          <h2 className="mt-1 text-2xl sm:text-3xl font-extrabold text-white tracking-tight flex items-center justify-center gap-2">
            <HelpCircle className="w-5 h-5 text-blue-400" aria-hidden="true" />
            <span>{t.faq.title}</span>
          </h2>
        </div>

        <div className="space-y-2.5">
          {t.faq.items.map((item, idx) => (
            <details key={idx} className="faq-item rounded-xl bg-[#0b0d15] border border-white/[0.08] open:border-blue-500/30">
              <summary className="flex items-center justify-between gap-4 px-5 py-4 cursor-pointer rounded-xl font-semibold text-slate-100 text-[15px] break-keep">
                <span>{item.q}</span>
                <ChevronDown className="faq-chevron w-4 h-4 shrink-0 text-slate-400" aria-hidden="true" />
              </summary>
              <p className="px-5 pb-5 text-sm text-slate-400 leading-relaxed break-keep">{item.a}</p>
            </details>
          ))}
        </div>
        {SUPPORT_EMAIL && (
          <p className="mt-5 text-center text-sm">
            <a href={`mailto:${SUPPORT_EMAIL}`} className="text-blue-400 hover:text-blue-300">{t.faq.support}</a>
          </p>
        )}
      </div>
    </section>
  )
}
