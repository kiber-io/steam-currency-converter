import { expect, test } from 'bun:test';
import { translations, matchesCurrency } from '../shared/i18n';
import { CURRENCIES } from '../shared/currencies';

test('Steam names and UI language tags resolve to the same translations', () => {
	for (const language of ['russian', 'Russian', 'ru', 'ru-RU', 'ru_RU']) {
		expect(translations(language).targetCurrency).toBe('Целевая валюта');
	}
	for (const language of ['english', 'en-US', 'german', '']) {
		expect(translations(language).targetCurrency).toBe('Target currency');
	}
});

test('Alt+C finds every currency by code and by either localized name', () => {
	for (const { code } of CURRENCIES) {
		expect(matchesCurrency(code, code.toLowerCase())).toBe(true);
		for (const language of ['ru', 'en']) {
			const name = translations(language).currencyName(code);
			expect(name).not.toBe(code);
			expect(matchesCurrency(code, name.toLowerCase())).toBe(true);
		}
	}
	expect(matchesCurrency('KZT', 'казахстанский')).toBe(true);
	expect(matchesCurrency('GBP', 'pound sterling')).toBe(true);
	expect(matchesCurrency('EUR', 'рубль')).toBe(false);
});
