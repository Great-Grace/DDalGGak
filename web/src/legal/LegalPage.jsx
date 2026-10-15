import { useEffect } from 'react'
import { useLanguage } from '../hooks/useLanguage'
import { LOGO_SRC } from '../constants'
import { LEGAL } from './content'

const PAGES = ['terms', 'privacy', 'refund']

export default function LegalPage({ page }) {
  const { lang, toggleLang } = useLanguage()
  const copy = LEGAL[lang]
  const doc = copy[page]

  useEffect(() => {
    document.title = `${doc.title} · DDalGGak`
  }, [doc.title])

  return (
    <div className="min-h-screen bg-[#07080b] text-slate-100 font-sans">
      <header className="border-b border-[#1b202e] bg-[#07080b]/90">
        <div className="max-w-3xl mx-auto px-4 sm:px-6 h-14 flex items-center justify-between">
          <a href="/" className="flex items-center gap-2 text-sm font-semibold text-slate-200 hover:text-white">
            <img src={LOGO_SRC} alt="" className="w-6 h-6 rounded-md" />
            <span>{copy.back}</span>
          </a>
          <button
            type="button"
            onClick={toggleLang}
            className="px-2.5 py-1 rounded-md border border-[#202638] bg-[#10131d] hover:bg-[#181d2c] text-xs font-semibold text-slate-300"
          >
            {copy.langToggle}
          </button>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 sm:px-6 py-12">
        <h1 className="text-3xl font-extrabold tracking-tight text-white">{doc.title}</h1>
        <p className="mt-2 text-xs text-slate-500">{copy.updated}</p>

        <div className="mt-8 space-y-7">
          {doc.sections.map(([heading, body]) => (
            <section key={heading}>
              <h2 className="text-base font-bold text-slate-100">{heading}</h2>
              <p className="mt-2 text-sm leading-relaxed text-slate-300 break-keep">{body}</p>
            </section>
          ))}
        </div>

        <nav className="mt-12 pt-6 border-t border-[#1b202e] flex flex-wrap gap-4 text-sm">
          {PAGES.filter((p) => p !== page).map((p) => (
            <a key={p} href={`/${p}/`} className="text-blue-400 hover:text-blue-300">{copy[p].title}</a>
          ))}
        </nav>
      </main>
    </div>
  )
}
