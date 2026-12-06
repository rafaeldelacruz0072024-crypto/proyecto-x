import React from 'react';
import { useTranslation } from 'react-i18next';

interface LanguageSwitcherProps {
    className?: string;
}

const LanguageSwitcher: React.FC<LanguageSwitcherProps> = ({ className = "" }) => {
    const { i18n } = useTranslation();

    const changeLanguage = (lng: string) => {
        i18n.changeLanguage(lng);
        localStorage.setItem('i18nextLng', lng);
    };

    const currentLang = i18n.resolvedLanguage || 'es';

    return (
        <div className={`flex shrink-0 items-center gap-0.5 rounded-xl border border-slate-800/80 bg-slate-950/60 p-0.5 sm:gap-1 sm:p-1 ${className}`}>
            {(['es', 'en', 'pt'] as const).map(lang => (
                <button key={lang} type="button" lang={lang}
                    aria-label={{ es: 'Español', en: 'English', pt: 'Português' }[lang]}
                    aria-pressed={currentLang === lang}
                    onClick={() => changeLanguage(lang)}
                    className={`min-h-9 rounded-lg px-2 text-xs font-black uppercase sm:px-3 ${currentLang === lang ? 'bg-phyzer-gold/15 text-phyzer-gold' : 'text-slate-400 hover:text-white'}`}>
                    {lang}
                </button>
            ))}
        </div>
    );
};

export default LanguageSwitcher;
