import { BUY_URL, LOGO_SRC, SUPPORT_EMAIL } from '../constants'

export default function Footer({ t }) {
  return (
      <footer className="relative z-10 border-t border-[#181d2a] bg-[#050609] py-8 px-4 sm:px-6">
        <div className="max-w-6xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4 text-xs text-slate-400">
          <div className="flex items-center gap-2">
            <img src={LOGO_SRC} alt="DDalGGak" className="w-4 h-4 rounded" />
            <span>{t.footer.copy}</span>
          </div>

          <div className="flex items-center gap-4">
          {SUPPORT_EMAIL && (
            <a href={`mailto:${SUPPORT_EMAIL}`} className="text-slate-300 hover:text-white">
              {t.footer.support}
            </a>
          )}
          <a
            href={BUY_URL}
            target="_blank"
            rel="noopener noreferrer"
            className="text-blue-400 hover:text-blue-300"
          >
            {t.footer.buyLink}
          </a>
          </div>
        </div>
      </footer>
  )
}
