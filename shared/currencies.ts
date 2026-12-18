export interface CurrencyInfo {
	code: string;
	symbol: string;
	/** true if the symbol goes before the amount ($19.99), false if after (999 ₽) */
	prefix: boolean;
}

export const CURRENCIES: CurrencyInfo[] = [
	{ code: 'RUB', symbol: '₽', prefix: false },
	{ code: 'KZT', symbol: '₸', prefix: false },
	{ code: 'USD', symbol: '$', prefix: true },
	{ code: 'EUR', symbol: '€', prefix: true },
	{ code: 'UAH', symbol: '₴', prefix: false },
	{ code: 'BYN', symbol: 'Br', prefix: false },
	{ code: 'AMD', symbol: '֏', prefix: false },
	{ code: 'AZN', symbol: '₼', prefix: false },
	{ code: 'UZS', symbol: 'сўм', prefix: false },
	{ code: 'KGS', symbol: 'сом', prefix: false },
	{ code: 'TJS', symbol: 'sm', prefix: false },
	{ code: 'GEL', symbol: '₾', prefix: false },
	{ code: 'MDL', symbol: 'L', prefix: false },
	{ code: 'TRY', symbol: '₺', prefix: true },
	{ code: 'CNY', symbol: 'CN¥', prefix: true },
	{ code: 'GBP', symbol: '£', prefix: true },
	{ code: 'JPY', symbol: '¥', prefix: true },
	{ code: 'CHF', symbol: 'CHF', prefix: true },
	{ code: 'KRW', symbol: '₩', prefix: true },
	{ code: 'INR', symbol: '₹', prefix: true },
	{ code: 'BRL', symbol: 'R$', prefix: true },
	{ code: 'AUD', symbol: 'A$', prefix: true },
	{ code: 'CAD', symbol: 'C$', prefix: true },
	{ code: 'NZD', symbol: 'NZ$', prefix: true },
	{ code: 'HKD', symbol: 'HK$', prefix: true },
	{ code: 'SGD', symbol: 'S$', prefix: true },
	{ code: 'MXN', symbol: 'Mex$', prefix: true },
	{ code: 'ARS', symbol: 'AR$', prefix: true },
	{ code: 'CLP', symbol: 'CLP', prefix: true },
	{ code: 'COP', symbol: 'COL$', prefix: true },
	{ code: 'PLN', symbol: 'zł', prefix: false },
	{ code: 'CZK', symbol: 'Kč', prefix: false },
	{ code: 'RON', symbol: 'lei', prefix: false },
	{ code: 'BGN', symbol: 'лв', prefix: false },
	{ code: 'RSD', symbol: 'дин', prefix: false },
	{ code: 'HUF', symbol: 'Ft', prefix: false },
	{ code: 'SEK', symbol: 'kr', prefix: false },
	{ code: 'NOK', symbol: 'kr', prefix: false },
	{ code: 'DKK', symbol: 'kr', prefix: false },
	{ code: 'ZAR', symbol: 'R', prefix: false },
	{ code: 'ILS', symbol: '₪', prefix: true },
	{ code: 'AED', symbol: 'AED', prefix: true },
	{ code: 'SAR', symbol: 'SAR', prefix: true },
	{ code: 'THB', symbol: '฿', prefix: true },
	{ code: 'IDR', symbol: 'Rp', prefix: true },
	{ code: 'MYR', symbol: 'RM', prefix: true },
	{ code: 'PHP', symbol: '₱', prefix: true },
	{ code: 'VND', symbol: '₫', prefix: true },
	{ code: 'TWD', symbol: 'NT$', prefix: true },
];

export const CURRENCY_BY_CODE: Record<string, CurrencyInfo> = Object.fromEntries(CURRENCIES.map((c) => [c.code, c]));

/** Currencies typically shown without decimal places */
export const ZERO_DECIMAL = new Set(['KZT', 'RUB', 'JPY', 'KRW', 'VND', 'CLP', 'IDR', 'ISK', 'HUF', 'TWD']);

/**
 * Symbol/text -> ISO code, longest match first so "CN¥" wins over "¥".
 * Only unambiguous mappings — ambiguous ones (kr, R, L) are intentionally skipped.
 * Includes Cyrillic Steam formats: "руб." (RUB), "тг"/"тенге" (KZT).
 */
export const SYMBOL_TO_CODE: Record<string, string> = {
	'CN¥': 'CNY',
	'Mex$': 'MXN',
	'COL$': 'COP',
	'NT$': 'TWD',
	'AED': 'AED',
	'SAR': 'SAR',
	'CLP': 'CLP',
	'AR$': 'ARS',
	'A$': 'AUD',
	'C$': 'CAD',
	'NZ$': 'NZD',
	'HK$': 'HKD',
	'S$': 'SGD',
	'R$': 'BRL',
	'руб.': 'RUB',
	'руб': 'RUB',
	'pуб.': 'RUB',
	'pуб': 'RUB',
	'тенге': 'KZT',
	'тг': 'KZT',
	'сўм': 'UZS',
	'сом': 'KGS',
	'лв': 'BGN',
	'дин': 'RSD',
	'zł': 'PLN',
	'Kč': 'CZK',
	'lei': 'RON',
	'Ft': 'HUF',
	'CHF': 'CHF',
	'Rp': 'IDR',
	'RM': 'MYR',
	'Br': 'BYN',
	'₸': 'KZT',
	'₽': 'RUB',
	'₴': 'UAH',
	'₾': 'GEL',
	'֏': 'AMD',
	'₼': 'AZN',
	'₺': 'TRY',
	'₩': 'KRW',
	'₹': 'INR',
	'₪': 'ILS',
	'฿': 'THB',
	'₱': 'PHP',
	'₫': 'VND',
	'£': 'GBP',
	'€': 'EUR',
	'$': 'USD',
	'¥': 'JPY',
};

/** Ordered symbol keys, longest first for correct matching */
export const SYMBOL_KEYS = Object.keys(SYMBOL_TO_CODE).sort((a, b) => b.length - a.length);
