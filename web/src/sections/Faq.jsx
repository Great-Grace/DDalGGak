import { HelpCircle } from 'lucide-react'

export default function Faq({ t }) {
  return (
        <section className="py-20 border-t border-[#1b202e] px-4 sm:px-6">
          <div className="max-w-3xl mx-auto">
            <div className="text-center mb-10">
              <span className="font-mono text-xs font-bold tracking-widest text-slate-500 uppercase">
                {t.faq.tag}
              </span>
              <h2 className="mt-1 text-2xl sm:text-3xl font-extrabold text-white tracking-tight flex items-center justify-center gap-2">
                <HelpCircle className="w-5 h-5 text-blue-400" />
                <span>{t.faq.title}</span>
              </h2>
            </div>

            <div className="space-y-4">
              {t.faq.items.map((item, idx) => (
                <div key={idx} className="p-5 rounded-xl bg-[#0b0d15] border border-[#1c2233]">
                  <h4 className="font-bold text-slate-200 text-sm mb-1.5 font-mono">
                    {item.q}
                  </h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    {item.a}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>
  )
}
