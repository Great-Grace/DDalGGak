import { useEffect, useRef } from 'react'
import { X, ShieldAlert, Apple, Terminal, Download, Monitor } from 'lucide-react'
import { downloadUrl } from '../constants'

export default function SecurityGuideModal({ isOpen, onClose, t, transactionId = '' }) {
  const closeRef = useRef(null)

  useEffect(() => {
    if (!isOpen) return undefined
    const previouslyFocused = document.activeElement
    closeRef.current?.focus()
    const onKeyDown = (e) => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', onKeyDown)
    return () => {
      window.removeEventListener('keydown', onKeyDown)
      if (previouslyFocused instanceof HTMLElement) previouslyFocused.focus()
    }
  }, [isOpen, onClose])

  if (!isOpen) return null

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/80 backdrop-blur-xs animate-fade-in">
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="guide-title"
        className="relative w-full max-w-xl bg-[#0e111a] border border-[#232a3d] rounded-2xl p-6 sm:p-7 shadow-2xl overflow-y-auto max-h-[90vh] font-sans"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Close Button */}
        <button
          ref={closeRef}
          type="button"
          onClick={onClose}
          aria-label={t.common.closeLabel}
          className="absolute top-5 end-5 p-1.5 rounded-lg text-slate-400 hover:text-white bg-[#151926] hover:bg-[#1d2336] transition"
        >
          <X className="w-4 h-4" aria-hidden="true" />
        </button>

        {/* Header */}
        <div className="flex items-start gap-3 mb-5 pe-8">
          <div className="p-2.5 rounded-xl bg-amber-500/10 border border-amber-500/20 text-amber-400 shrink-0">
            <ShieldAlert className="w-5 h-5" />
          </div>
          <div>
            <h3 id="guide-title" className="text-base font-bold text-white tracking-tight">{t.guide.title}</h3>
            <p className="text-xs text-slate-400 mt-1 leading-relaxed">{t.guide.subtitle}</p>
          </div>
        </div>

        {transactionId && (
          <div role="status" className="p-4 rounded-xl bg-emerald-500/10 border border-emerald-500/25 mb-3 text-xs leading-relaxed break-keep">
            <p className="font-semibold text-emerald-200">{t.guide.purchasedTitle}</p>
            <p className="mt-1 text-emerald-100/80">{t.guide.purchasedBody}</p>
            <div className="mt-3 flex flex-wrap gap-2">
              <a
                href={downloadUrl(transactionId)}
                className="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-emerald-500 hover:bg-emerald-400 text-[#04140c] text-sm font-bold transition"
              >
                <Apple className="w-4 h-4" aria-hidden="true" />
                {t.guide.downloadBtn}
              </a>
              <a
                href={downloadUrl(transactionId, 'windows')}
                className="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-emerald-500 hover:bg-emerald-400 text-[#04140c] text-sm font-bold transition"
              >
                <Download className="w-4 h-4" aria-hidden="true" />
                {t.guide.downloadWinBtn}
              </a>
            </div>
            <p className="mt-2 text-emerald-100/60">
              {t.guide.orderLabel} <code className="font-mono select-all">{transactionId}</code>
            </p>
          </div>
        )}

        {/* macOS 15+ */}
        <div className="p-4 rounded-xl bg-[#090b12] border border-[#1b2133] mb-3">
          <div className="flex items-center gap-2 mb-2 text-sm font-semibold text-slate-200">
            <Apple className="w-4 h-4 text-slate-300" />
            <span>{t.guide.macTitle}</span>
          </div>
          <ol className="list-decimal ps-5 space-y-1.5 text-xs text-slate-300 leading-relaxed break-keep">
            {t.guide.mac15.map((step) => <li key={step}>{step}</li>)}
          </ol>
        </div>

        {/* macOS 14 */}
        <div className="p-4 rounded-xl bg-[#090b12] border border-[#1b2133] mb-3">
          <div className="mb-1.5 text-sm font-semibold text-slate-200">{t.guide.mac14Title}</div>
          <p className="text-xs text-slate-300 leading-relaxed break-keep">{t.guide.mac14}</p>
        </div>

        {/* Windows */}
        <div className="p-4 rounded-xl bg-[#090b12] border border-[#1b2133] mb-3">
          <div className="flex items-center gap-2 mb-2 text-sm font-semibold text-slate-200">
            <Monitor className="w-4 h-4 text-slate-300" aria-hidden="true" />
            <span>{t.guide.winTitle}</span>
          </div>
          <ol className="list-decimal ps-5 space-y-1.5 text-xs text-slate-300 leading-relaxed break-keep">
            {t.guide.win.map((step) => <li key={step}>{step}</li>)}
          </ol>
        </div>

        {/* Permissions */}
        <div className="p-4 rounded-xl bg-[#090b12] border border-[#1b2133] mb-3">
          <div className="mb-2 text-sm font-semibold text-slate-200">{t.guide.permTitle}</div>
          <ol className="list-decimal ps-5 space-y-1.5 text-xs text-slate-300 leading-relaxed break-keep">
            {t.guide.perm.map((step) => <li key={step}>{step}</li>)}
          </ol>
        </div>

        {/* Terminal */}
        <div className="p-4 rounded-xl bg-[#090b12] border border-[#1b2133] mb-5">
          <div className="flex items-center gap-2 mb-1.5 text-sm font-semibold text-slate-200">
            <Terminal className="w-4 h-4 text-slate-300" />
            <span>{t.guide.advTitle}</span>
          </div>
          <p className="text-xs text-slate-400 mb-2 break-keep">{t.guide.advDesc}</p>
          <code className="block overflow-x-auto whitespace-nowrap rounded-lg bg-black/50 px-3 py-2 font-mono text-[11px] text-emerald-300 select-all">
            {t.guide.cmd}
          </code>
        </div>

        <div className="flex justify-end pt-4 border-t border-[#1b2133]">
          <button
            type="button"
            onClick={onClose}
            className="px-4 py-2 rounded-lg bg-blue-600 hover:bg-blue-500 text-white text-sm font-semibold transition"
          >
            {t.guide.closeBtn}
          </button>
        </div>
      </div>
    </div>
  )
}
