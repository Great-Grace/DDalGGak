import React, { useState } from 'react'
import { TRANSLATIONS } from './translations'
import MechanicalDesk from './components/MechanicalDesk'
import SecurityGuideModal from './components/SecurityGuideModal'
import { Globe, ArrowRight, ExternalLink, HelpCircle, ShieldAlert, Check } from 'lucide-react'

export default function App() {
  const [lang, setLang] = useState('ko')
  const [isGuideOpen, setIsGuideOpen] = useState(false)
  const t = TRANSLATIONS[lang]

  const toggleLanguage = () => {
    setLang(prev => (prev === 'ko' ? 'en' : 'ko'))
  }

  const BUY_URL = import.meta.env.VITE_BUY_URL || "https://buymeacoffee.com/ddalggak"

  return (
    <div className="min-h-screen bg-[#07080b] text-slate-100 flex flex-col font-sans selection:bg-blue-600 selection:text-white relative">
      {/* Precision Blueprint Grid & Dot Matrix */}
      <div className="fixed inset-0 pointer-events-none z-0 blueprint-grid opacity-50" />
      <div className="fixed inset-0 pointer-events-none z-0 dot-grid opacity-25" />

      {/* Top Console Navigation Bar */}
      <header className="sticky top-0 z-40 w-full border-b border-[#1b202e] bg-[#07080b]/90 backdrop-blur-md">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 h-14 flex items-center justify-between">
          {/* Logo & Brand */}
          <div className="flex items-center gap-2.5">
            <img src="/DDalGGakIcon.svg" alt="DDalGGak" className="w-7 h-7 rounded-md" />
            <div className="flex items-baseline gap-1.5 font-mono">
              <span className="font-extrabold text-sm text-white tracking-tight">
                {t.nav.brand}
              </span>
              <span className="text-[11px] text-slate-500 font-semibold">
                {t.nav.subBrand}
              </span>
              <span className="text-[9px] px-1.5 py-0.2 rounded bg-[#161a26] border border-[#262e42] text-slate-400">
                MK-II
              </span>
            </div>
          </div>

          {/* Desktop Nav Links */}
          <nav className="hidden md:flex items-center gap-6 text-xs font-mono uppercase tracking-wider text-slate-400">
            <a href="#desk" className="hover:text-white transition">{t.nav.desk}</a>
            <a href="#story" className="hover:text-white transition">{t.nav.story}</a>
            <a href="#specs" className="hover:text-white transition">{t.nav.specs}</a>
            <a href="#pricing" className="hover:text-white transition">{t.nav.pricing}</a>
          </nav>

          {/* Controls */}
          <div className="flex items-center gap-2.5">
            {/* Language Switch */}
            <button
              onClick={toggleLanguage}
              className="flex items-center gap-1.5 px-2.5 py-1 rounded-md border border-[#202638] bg-[#10131d] hover:bg-[#181d2c] text-xs font-mono text-slate-300 transition"
              title="Switch Language"
            >
              <Globe className="w-3.5 h-3.5 text-blue-400" />
              <span>{lang === 'ko' ? 'EN' : 'KO'}</span>
            </button>

            {/* Direct Buy CTA */}
            <a
              href={BUY_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-1.5 px-3 py-1 rounded-md bg-blue-600 hover:bg-blue-500 text-white font-mono text-xs font-semibold tracking-wide transition shadow-sm"
            >
              <span>{t.nav.buyNow}</span>
              <ExternalLink className="w-3 h-3" />
            </a>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="relative z-10 flex-grow">
        {/* Hero Section: The Mechanical Desk */}
        <section id="desk" className="pt-16 pb-14 px-4 sm:px-6 max-w-6xl mx-auto text-center">
          {/* Header Status Tag */}
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#111420] border border-[#20273a] font-mono text-[11px] text-blue-400 mb-6">
            <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse" />
            <span>{t.hero.badge}</span>
          </div>

          {/* Main Title: Bold & Direct */}
          <h1 className="text-4xl sm:text-6xl lg:text-7xl font-extrabold tracking-tight leading-[1.08] text-white max-w-4xl mx-auto">
            <span className="block text-slate-300">{t.hero.titleLine1}</span>
            <span className="block mt-1 bg-gradient-to-r from-white via-slate-100 to-slate-400 bg-clip-text text-transparent">
              {t.hero.titleLine2}
            </span>
          </h1>

          <p className="mt-5 text-sm sm:text-base text-slate-400 max-w-2xl mx-auto leading-relaxed">
            {t.hero.subtitle}
          </p>

          {/* Hero CTAs */}
          <div className="mt-7 mb-10 flex flex-col sm:flex-row items-center justify-center gap-3">
            <a
              href={BUY_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="w-full sm:w-auto px-7 py-3 rounded-xl bg-blue-600 hover:bg-blue-500 text-white font-mono font-bold text-xs uppercase tracking-wider transition shadow-lg flex items-center justify-center gap-2 group"
            >
              <span>{t.hero.ctaPrimary}</span>
              <ArrowRight className="w-3.5 h-3.5 group-hover:translate-x-0.5 transition" />
            </a>

            <button
              onClick={() => setIsGuideOpen(true)}
              className="w-full sm:w-auto px-5 py-3 rounded-xl bg-[#111420] hover:bg-[#181d2c] border border-[#202638] text-slate-300 font-mono text-xs uppercase tracking-wider transition flex items-center justify-center gap-1.5"
            >
              <ShieldAlert className="w-3.5 h-3.5 text-amber-400" />
              <span>{lang === 'ko' ? '설치/보안 가이드' : 'OS Security Guide'}</span>
            </button>
          </div>

          <p className="text-[11px] font-mono text-slate-500 mb-6">
            {t.hero.hint}
          </p>

          {/* The Live Interactive Desk Workstation */}
          <MechanicalDesk t={t} />
        </section>

        {/* Section: The Manifesto / Why We Built It (Editorial Layout) */}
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

        {/* Section: Hardware Specification Table (Teenage Engineering Style) */}
        <section id="specs" className="py-20 border-t border-[#1b202e] px-4 sm:px-6">
          <div className="max-w-4xl mx-auto">
            <div className="text-center mb-10">
              <span className="font-mono text-xs font-bold tracking-widest text-slate-500 uppercase">
                {t.specs.tag}
              </span>
              <h2 className="mt-1 text-2xl sm:text-3xl font-extrabold text-white tracking-tight">
                {t.specs.title}
              </h2>
              <p className="mt-2 text-xs sm:text-sm text-slate-400">
                {t.specs.subtitle}
              </p>
            </div>

            {/* High-density Spec Sheet Table */}
            <div className="rounded-xl bg-[#0c0e16] border border-[#1e2436] overflow-hidden shadow-xl">
              {t.specs.items.map((item, idx) => (
                <div key={idx} className="spec-row text-xs hover:bg-[#121622] transition-colors">
                  <span className="text-slate-400 font-medium">{item.label}</span>
                  <span className="text-slate-200 font-semibold text-right">{item.val}</span>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Section: CNC Aluminum Lifetime Pass ($2.00) */}
        <section id="pricing" className="py-20 border-t border-[#1b202e] bg-[#090b12]/70 px-4 sm:px-6">
          <div className="max-w-3xl mx-auto">
            <div className="text-center mb-10">
              <span className="font-mono text-xs font-bold tracking-widest text-emerald-400 uppercase">
                {t.pricing.tag}
              </span>
              <h2 className="mt-1 text-3xl sm:text-4xl font-extrabold text-white tracking-tight">
                {t.pricing.title}
              </h2>
              <p className="mt-2 text-xs sm:text-sm text-slate-400">
                {t.pricing.subtitle}
              </p>
            </div>

            {/* Aluminum Metal Pass Card */}
            <div className="relative rounded-2xl p-6 sm:p-9 bg-[#0d1018] border border-[#2a3246] shadow-2xl">
              {/* Pass Serial Bar */}
              <div className="flex items-center justify-between pb-5 border-b border-[#1b202e] font-mono text-xs text-slate-500">
                <div className="flex items-center gap-2">
                  <span className="w-2 h-2 rounded-full bg-emerald-400" />
                  <span>SN: DD-MK2-2026-LIFETIME</span>
                </div>
                <span className="px-2 py-0.5 rounded bg-blue-500/10 border border-blue-500/30 text-blue-400 text-[10px] font-bold">
                  {t.pricing.badge}
                </span>
              </div>

              {/* Price & Primary Action */}
              <div className="flex flex-col sm:flex-row items-center justify-between gap-6 py-7 border-b border-[#1b202e]">
                <div>
                  <span className="text-[11px] font-mono uppercase tracking-widest text-slate-500">
                    ONE-TIME LIFETIME ACCESS
                  </span>
                  <div className="flex items-baseline gap-2 mt-1">
                    <span className="text-5xl sm:text-6xl font-black font-mono text-white">
                      {t.pricing.price}
                    </span>
                    <span className="text-xs font-mono text-slate-400">
                      / {t.pricing.period}
                    </span>
                  </div>
                </div>

                <a
                  href={BUY_URL}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="w-full sm:w-auto px-8 py-3.5 rounded-xl bg-blue-600 hover:bg-blue-500 text-white font-mono font-bold text-xs uppercase tracking-wider transition shadow-lg flex items-center justify-center gap-2 group"
                >
                  <span>{t.pricing.cta}</span>
                  <ArrowRight className="w-3.5 h-3.5 group-hover:translate-x-1 transition" />
                </a>
              </div>

              {/* Clean Feature Bullets */}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-6 font-mono text-xs">
                {t.pricing.features.map((feat, idx) => (
                  <div key={idx} className="flex items-start gap-2.5 text-slate-300">
                    <Check className="w-4 h-4 text-emerald-400 flex-shrink-0 mt-0.5" />
                    <span>{feat}</span>
                  </div>
                ))}
              </div>

              {/* Note & Security Guarantee */}
              <div className="mt-7 pt-5 border-t border-[#1b202e] font-mono flex flex-col sm:flex-row items-center justify-between text-[11px] text-slate-400 gap-2">
                <span>{t.pricing.note}</span>
                <span className="text-emerald-400">{t.pricing.guarantee}</span>
              </div>
            </div>
          </div>
        </section>

        {/* Section: No-Bullshit FAQ */}
        <section className="py-20 border-t border-[#1b202e] px-4 sm:px-6">
          <div className="max-w-3xl mx-auto">
            <div className="text-center mb-10">
              <span className="font-mono text-xs font-bold tracking-widest text-slate-500 uppercase">
                {t.faq.tag}
              </span>
              <h2 className="mt-1 text-2xl sm:text-3xl font-extrabold text-white tracking-tight flex items-center justify-center gap-2">
                <HelpCircle className="w-5 h-5 text-blue-400" />
                <span>{t.faq.title}</span>
              </h2>
            </div>

            <div className="space-y-4">
              {t.faq.items.map((item, idx) => (
                <div key={idx} className="p-5 rounded-xl bg-[#0b0d15] border border-[#1c2233]">
                  <h4 className="font-bold text-slate-200 text-sm mb-1.5 font-mono">
                    {item.q}
                  </h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    {item.a}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>
      </main>

      {/* Security Guide Modal */}
      <SecurityGuideModal 
        isOpen={isGuideOpen} 
        onClose={() => setIsGuideOpen(false)} 
        t={t} 
      />

      {/* Clean Minimalist Craft Footer */}
      <footer className="relative z-10 border-t border-[#181d2a] bg-[#050609] py-8 px-4 sm:px-6">
        <div className="max-w-6xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4 font-mono text-xs text-slate-500">
          <div className="flex items-center gap-2">
            <img src="/DDalGGakIcon.svg" alt="DDalGGak" className="w-4 h-4 rounded" />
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
    </div>
  )
}
