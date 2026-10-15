import { Headphones, Zap, ShieldCheck } from 'lucide-react'

// Language-neutral headline figures for the 3 story points (order matches t.story.points)
const CARDS = [
  { Icon: Headphones, stat: '44.1kHz', color: '142 227 160' },
  { Icon: Zap, stat: '0.8ms', color: '91 155 245' },
  { Icon: ShieldCheck, stat: '0 byte', color: '217 137 74' }
]

export default function Story({ t }) {
  return (
    <section id="story" className="py-20 border-t border-white/[0.06] bg-[#090b12]/70 px-4 sm:px-6">
      <div className="max-w-5xl mx-auto">
        <div className="grid grid-cols-1 md:grid-cols-12 gap-8 md:gap-12 items-start">
          <div className="md:col-span-5 space-y-3">
            <span className="block leading-6 font-mono text-xs font-bold tracking-widest text-blue-400 uppercase">{t.story.tag}</span>
            <h2 className="text-2xl sm:text-3xl font-extrabold text-white tracking-tight leading-snug sm:leading-9 break-keep">
              {t.story.heading}
            </h2>
          </div>
          <div className="md:col-span-7 space-y-4 text-[15px] leading-relaxed text-slate-300 break-keep">
            <p>{t.story.p1}</p>
            <p className="text-slate-400">{t.story.p2}</p>
          </div>
        </div>

        <blockquote className="my-12 px-6 py-7 rounded-2xl border border-blue-500/25 bg-linear-to-br from-blue-500/10 to-transparent text-center text-lg sm:text-xl font-semibold text-white leading-relaxed sm:leading-7 break-keep">
          {t.story.quote}
        </blockquote>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          {t.story.points.map((pt, i) => {
            const { Icon, stat, color } = CARDS[i]
            return (
              <article key={pt.num} className="rounded-2xl p-6 bg-[#0d1018] border border-white/[0.07]" style={{ '--accent': color }}>
                <div className="flex items-center justify-between">
                  <span className="inline-flex w-10 h-10 items-center justify-center rounded-xl border" style={{ background: 'rgb(var(--accent) / 0.12)', borderColor: 'rgb(var(--accent) / 0.4)' }}>
                    <Icon className="w-5 h-5" style={{ color: 'rgb(var(--accent))' }} aria-hidden="true" />
                  </span>
                  <span className="font-mono text-xs text-slate-500">{pt.num}</span>
                </div>
                <div className="mt-5 font-mono text-3xl font-black tracking-tight" style={{ color: 'rgb(var(--accent))' }}>{stat}</div>
                <h3 className="mt-2 font-bold text-white break-keep">{pt.title}</h3>
                <p className="mt-2 text-sm text-slate-400 leading-relaxed break-keep">{pt.desc}</p>
              </article>
            )
          })}
        </div>
      </div>
    </section>
  )
}
