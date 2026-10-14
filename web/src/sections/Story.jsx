
export default function Story({ t }) {
  return (
        <section id="story" className="py-20 border-t border-[#1b202e] bg-[#090b12]/70 px-4 sm:px-6">
          <div className="max-w-5xl mx-auto grid grid-cols-1 md:grid-cols-12 gap-10 items-start">
            {/* Left Column: Heading & Pullquote */}
            <div className="md:col-span-5 space-y-4">
              <span className="font-mono text-xs font-bold tracking-widest text-blue-400 uppercase">
                {t.story.tag}
              </span>
              <h2 className="text-2xl sm:text-3xl font-extrabold text-white tracking-tight leading-snug">
                {t.story.heading}
              </h2>
              <div className="p-4 rounded-xl bg-[#0f121a] border border-[#1e2434] text-xs font-mono text-slate-300 leading-relaxed italic border-l-4 border-l-blue-500">
                {t.story.quote}
              </div>
            </div>

            {/* Right Column: Narrative & 3 Core Principles */}
            <div className="md:col-span-7 space-y-6">
              <p className="text-sm text-slate-300 leading-relaxed">
                {t.story.p1}
              </p>
              <p className="text-sm text-slate-400 leading-relaxed">
                {t.story.p2}
              </p>

              {/* 3 Numbered Hardware Truths */}
              <div className="space-y-4 pt-4 border-t border-[#1b202e]">
                {t.story.points.map((pt) => (
                  <div key={pt.num} className="flex items-start gap-4">
                    <span className="font-mono text-sm font-bold text-blue-400 mt-0.5">
                      {pt.num}
                    </span>
                    <div>
                      <h4 className="font-bold text-sm text-white">
                        {pt.title}
                      </h4>
                      <p className="text-xs text-slate-400 mt-1 leading-relaxed">
                        {pt.desc}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </section>
  )
}
