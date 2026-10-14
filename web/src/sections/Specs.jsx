
export default function Specs({ t }) {
  return (
        <section id="specs" className="py-20 border-t border-[#1b202e] px-4 sm:px-6">
          <div className="max-w-4xl mx-auto">
            <div className="text-center mb-10">
              <span className="font-mono text-xs font-bold tracking-widest text-slate-500 uppercase">
                {t.specs.tag}
              </span>
              <h2 className="mt-1 text-2xl sm:text-3xl font-extrabold text-white tracking-tight">
                {t.specs.title}
              </h2>
              <p className="mt-2 text-xs sm:text-sm text-slate-400">
                {t.specs.subtitle}
              </p>
            </div>

            {/* High-density Spec Sheet Table */}
            <div className="rounded-xl bg-[#0c0e16] border border-[#1e2436] overflow-hidden shadow-xl">
              {t.specs.items.map((item, idx) => (
                <div key={idx} className="spec-row text-xs hover:bg-[#121622] transition-colors">
                  <span className="text-slate-400 font-medium">{item.label}</span>
                  <span className="text-slate-200 font-semibold text-right">{item.val}</span>
                </div>
              ))}
            </div>
          </div>
        </section>
  )
}
