import { BUY_URL, LOGO_SRC } from '../constants'

export default function Footer({ t }) {
  return (
      <footer className="relative z-10 border-t border-[#181d2a] bg-[#050609] py-8 px-4 sm:px-6">
        <div className="max-w-6xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4 font-mono text-xs text-slate-500">
          <div className="flex items-center gap-2">
            <img src={LOGO_SRC} alt="DDalGGak" className="w-4 h-4 rounded" />
            <span>{t.footer.copy}</span>
          </div>

          <a
            href={BUY_URL}
            target="_blank"
            rel="noopener noreferrer"
            className="text-blue-400 hover:text-blue-300"
          >
            {t.footer.buyLink}
          </a>
        </div>
      </footer>
  )
}
