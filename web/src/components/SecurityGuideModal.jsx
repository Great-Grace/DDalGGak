import { useEffect, useRef } from 'react'
import { X, ShieldAlert, CheckCircle2, Apple, Monitor } from 'lucide-react'

export default function SecurityGuideModal({ isOpen, onClose, t }) {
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
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/80 backdrop-blur-sm animate-fade-in">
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
          className="absolute top-5 right-5 p-1.5 rounded-lg text-slate-400 hover:text-white bg-[#151926] hover:bg-[#1d2336] transition"
        >
          <X className="w-4 h-4" aria-hidden="true" />
        </button>

        {/* Header */}
        <div className="flex items-start gap-3 mb-5 pr-8">
          <div className="p-2.5 rounded-xl bg-amber-500/10 border border-amber-500/20 text-amber-400 flex-shrink-0">
            <ShieldAlert className="w-5 h-5" />
          </div>
          <div>
            <h3 id="guide-title" className="text-base font-bold text-white tracking-tight">{t.guide.title}</h3>
            <p className="text-xs text-slate-400 mt-1 leading-relaxed">{t.guide.subtitle}</p>
          </div>
        </div>

        {/* macOS Section */}
        <div className="p-4 rounded-xl bg-[#090b12] border border-[#1b2133] mb-3.5">
          <div className="flex items-center gap-2 mb-2 font-mono text-xs font-semibold text-slate-200">
            <Apple className="w-4 h-4 text-slate-300" />
            <span>{t.guide.macTitle}</span>
          </div>
          <p className="text-xs text-slate-300 leading-relaxed font-sans">
            {t.guide.macStep}
          </p>
        </div>

        {/* Windows Section */}
        <div className="p-4 rounded-xl bg-[#090b12] border border-[#1b2133] mb-5">
          <div className="flex items-center gap-2 mb-2 font-mono text-xs font-semibold text-slate-200">
            <Monitor className="w-4 h-4 text-slate-300" />
            <span>{t.guide.winTitle}</span>
          </div>
          <p className="text-xs text-slate-300 leading-relaxed font-sans">
            {t.guide.winStep}
          </p>
        </div>

        {/* Footer Guarantee */}
        <div className="flex items-center justify-between pt-4 border-t border-[#1b2133]">
          <div className="flex items-center gap-1.5 text-xs text-emerald-400 font-mono">
            <CheckCircle2 className="w-3.5 h-3.5" />
            <span>100% Virus & Malware Free</span>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="px-4 py-2 rounded-lg bg-blue-600 hover:bg-blue-500 text-white font-mono text-xs font-semibold transition"
          >
            {t.guide.closeBtn || 'OK'}
          </button>
        </div>
      </div>
    </div>
  )
}
