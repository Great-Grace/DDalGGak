import { LOGO_SRC, SUPPORT_EMAIL } from '../constants'

export default function Footer({ t }) {
  const linkClass = 'text-slate-300 hover:text-white'
  return (
      <footer className="relative z-10 border-t border-[#181d2a] bg-[#050609] py-8 px-4 sm:px-6">
        <div className="max-w-6xl mx-auto flex flex-col gap-4 text-xs text-slate-400">
          <div className="flex flex-col sm:flex-row items-center justify-between gap-4">
            <div className="flex items-center gap-2">
              <img src={LOGO_SRC} alt="DDalGGak" className="w-4 h-4 rounded" />
              <span>{t.footer.copy}</span>
            </div>

            <nav aria-label={t.footer.legalLabel} className="flex flex-wrap items-center justify-center gap-x-4 gap-y-2">
              <a href="/terms/" className={linkClass}>{t.footer.terms}</a>
              <a href="/privacy/" className={linkClass}>{t.footer.privacy}</a>
              <a href="/refund/" className={linkClass}>{t.footer.refund}</a>
              {SUPPORT_EMAIL && (
                <a href={`mailto:${SUPPORT_EMAIL}`} className={linkClass}>{t.footer.support}</a>
              )}
              <a href="#pricing" className="text-blue-400 hover:text-blue-300">{t.footer.buyLink}</a>
            </nav>
          </div>
          <p className="text-center sm:text-start text-slate-500 break-keep">{t.footer.mor}</p>
        </div>
      </footer>
  )
}
