import { en, currencyNames as enNames } from './locales/en';
import { ru, currencyNames as ruNames } from './locales/ru';

function currencyNames(locale: string, overrides: Record<string, string>) {
	const names = typeof Intl.DisplayNames === 'function' && Intl.DisplayNames.supportedLocalesOf(locale).length
		? new Intl.DisplayNames(locale, { type: 'currency', fallback: 'none' })
		: undefined;
	return (code: string) => {
		const name = overrides[code] ?? names?.of(code) ?? code;
		return name.charAt(0).toUpperCase() + name.slice(1);
	};
}

const locales = {
	en: { ...en, currencyName: currencyNames('en', enNames) },
	ru: { ...ru, currencyName: currencyNames('ru', ruNames) },
};

export function translations(language: string) {
	const code = language.trim().toLowerCase().split(/[-_]/)[0];
	return code === 'russian' || code === 'ru' ? locales.ru : locales.en;
}

export function matchesCurrency(code: string, query: string): boolean {
	return code.toLowerCase().includes(query) ||
		Object.values(locales).some((locale) => locale.currencyName(code).toLowerCase().includes(query));
}
