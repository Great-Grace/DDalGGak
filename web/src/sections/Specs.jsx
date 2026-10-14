export default function Specs({ t }) {
  return (
    <section id="specs" className="py-20 border-t border-white/[0.06] px-4 sm:px-6">
      <div className="max-w-4xl mx-auto">
        <div className="text-center mb-10">
          <span className="font-mono text-xs font-bold tracking-widest text-slate-400 uppercase">{t.specs.tag}</span>
          <h2 className="mt-1 text-2xl sm:text-3xl font-extrabold text-white tracking-tight">{t.specs.title}</h2>
          <p className="mt-2 text-sm text-slate-400 break-keep">{t.specs.subtitle}</p>
        </div>

        <dl className="grid grid-cols-2 lg:grid-cols-4 gap-3 mb-8">
          {t.specs.highlights.map((h) => (
            <div key={h.label} className="rounded-2xl p-5 sm:p-6 bg-gradient-to-b from-[#12151f] to-[#0b0d14] border border-white/[0.08] text-center">
              <dd className="font-mono font-black text-white leading-none order-1">
                <span className="text-4xl sm:text-5xl tracking-tight">{h.val}</span>
                <span className="ml-1 text-base sm:text-lg text-blue-400">{h.unit}</span>
              </dd>
              <dt className="mt-3 text-sm text-slate-400">{h.label}</dt>
            </div>
          ))}
        </dl>

        <h3 className="mb-3 text-sm font-semibold text-slate-400">{t.specs.fullTable}</h3>
        <div className="rounded-xl bg-[#0c0e16] border border-white/[0.08] overflow-hidden">
          {t.specs.items.map((item, idx) => (
            <div key={idx} className="spec-row text-[13px] hover:bg-white/[0.03] transition-colors">
              <span className="text-slate-400 shrink-0">{item.label}</span>
              <span className="text-slate-200 font-medium text-right break-keep">{item.val}</span>
            </div>
          ))}
        </div>
      </div>
    </section>
  )
}
