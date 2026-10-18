import { useCallback, useState } from 'react'
import { paddleLocale } from './i18n/languages'
import { useLanguage } from './hooks/useLanguage'
import SecurityGuideModal from './components/SecurityGuideModal'
import Header from './sections/Header'
import Hero from './sections/Hero'
import Story from './sections/Story'
import Specs from './sections/Specs'
import Pricing from './sections/Pricing'
import Faq from './sections/Faq'
import Footer from './sections/Footer'
import { openCheckout } from './checkout/paddle'
import { PURCHASE_STORAGE_KEY } from './constants'

function readSavedTransaction() {
  try {
    return window.localStorage.getItem(PURCHASE_STORAGE_KEY) || ''
  } catch {
    return ''
  }
}

export default function App() {
  const { lang, t, changeLang } = useLanguage()
  const [isGuideOpen, setIsGuideOpen] = useState(false)
  // Paddle transaction ID of this browser's purchase; it unlocks /api/download.
  const [transactionId, setTransactionId] = useState(readSavedTransaction)
  const [checkoutStatus, setCheckoutStatus] = useState('idle') // idle | loading | error

  const handleBuy = useCallback(async () => {
    setCheckoutStatus('loading')
    try {
      await openCheckout({
        locale: paddleLocale(lang),
        onComplete: (id) => {
          setTransactionId(id)
          try {
            window.localStorage.setItem(PURCHASE_STORAGE_KEY, id)
          } catch {
            // storage unavailable: the download button still works for this visit
          }
          setIsGuideOpen(true)
        },
      })
      setCheckoutStatus('idle')
    } catch {
      setCheckoutStatus('error')
    }
  }, [lang])

  return (
    <div className="min-h-screen bg-[#07080b] text-slate-100 flex flex-col font-sans selection:bg-blue-600 selection:text-white relative">
      {/* Precision Blueprint Grid & Dot Matrix */}
      <div className="fixed inset-0 pointer-events-none z-0 blueprint-grid opacity-50" aria-hidden="true" />
      <div className="fixed inset-0 pointer-events-none z-0 dot-grid opacity-25" aria-hidden="true" />

      <Header t={t} lang={lang} onChangeLang={changeLang} />

      <main className="relative z-10 grow">
        <Hero t={t} onOpenGuide={() => setIsGuideOpen(true)} />
        <Story t={t} />
        <Specs t={t} />
        <Pricing t={t} onOpenGuide={() => setIsGuideOpen(true)} onBuy={handleBuy} checkoutStatus={checkoutStatus} transactionId={transactionId} />
        <Faq t={t} />
      </main>

      <SecurityGuideModal isOpen={isGuideOpen} onClose={() => setIsGuideOpen(false)} t={t} transactionId={transactionId} />

      <Footer t={t} />
    </div>
  )
}
