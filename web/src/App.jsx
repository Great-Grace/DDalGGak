import { useCallback, useState } from 'react'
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

export default function App() {
  const { t, toggleLang } = useLanguage()
  const [isGuideOpen, setIsGuideOpen] = useState(false)
  const [hasPurchased, setHasPurchased] = useState(false)
  const [checkoutStatus, setCheckoutStatus] = useState('idle') // idle | loading | error

  const handleBuy = useCallback(async () => {
    setCheckoutStatus('loading')
    try {
      await openCheckout({
        onComplete: () => {
          setHasPurchased(true)
          setIsGuideOpen(true)
        },
      })
      setCheckoutStatus('idle')
    } catch {
      setCheckoutStatus('error')
    }
  }, [])

  return (
    <div className="min-h-screen bg-[#07080b] text-slate-100 flex flex-col font-sans selection:bg-blue-600 selection:text-white relative">
      {/* Precision Blueprint Grid & Dot Matrix */}
      <div className="fixed inset-0 pointer-events-none z-0 blueprint-grid opacity-50" aria-hidden="true" />
      <div className="fixed inset-0 pointer-events-none z-0 dot-grid opacity-25" aria-hidden="true" />

      <Header t={t} onToggleLang={toggleLang} />

      <main className="relative z-10 grow">
        <Hero t={t} onOpenGuide={() => setIsGuideOpen(true)} />
        <Story t={t} />
        <Specs t={t} />
        <Pricing t={t} onOpenGuide={() => setIsGuideOpen(true)} onBuy={handleBuy} checkoutStatus={checkoutStatus} />
        <Faq t={t} />
      </main>

      <SecurityGuideModal isOpen={isGuideOpen} onClose={() => setIsGuideOpen(false)} t={t} hasPurchased={hasPurchased} />

      <Footer t={t} />
    </div>
  )
}
