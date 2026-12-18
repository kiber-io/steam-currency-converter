local logger     = require("logger")
local millennium = require("millennium")
local http       = require("http")
local json       = require("json")

-- Sources of rates, in the order they are tried. All of them are per 1 USD, so the figures
-- of one answer are never mixed with the figures of another. The primary one was once down
-- for two days; the second is a CDN copy of another service and knows every currency of the plugin.
local RATES_SOURCES = {
	{
		name = "open.er-api.com",
		url = "https://open.er-api.com/v6/latest/USD",
		-- the table of rates is under "rates", the keys are upper-case
		get_rates = function(data)
			return data.rates
		end,
	},
	{
		name = "jsdelivr currency-api",
		url = "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/usd.min.json",
		-- the table of rates is under "usd", the keys are lower-case: they are raised here
		get_rates = function(data)
			if type(data.usd) ~= "table" then
				return nil
			end
			local out = {}
			for code, rate in pairs(data.usd) do
				if type(code) == "string" and type(rate) == "number" then
					out[code:upper()] = rate
				end
			end
			return out
		end,
	},
}

local CACHE_TTL = 24 * 3600

local rates = nil
local rates_source = nil
local fetched_at = 0
local last_attempt = 0
local FETCH_COOLDOWN = 60

local function valid_currency(code)
	return type(code) == "string" and code:match("^[A-Za-z][A-Za-z][A-Za-z]$") ~= nil
end

local function valid_rate(rate)
	return type(rate) == "number" and rate > 0 and rate < math.huge
end

local function count_rates(tbl)
	local n = 0
	for code, rate in pairs(tbl) do
		if valid_currency(code) and valid_rate(rate) then
			n = n + 1
		end
	end
	return n
end

local function fetch_rates(force)
	local now = os.time()
	-- don't hammer the sources when offline: retry at most once per cooldown
	if not force and (now - last_attempt) < FETCH_COOLDOWN then
		return rates ~= nil
	end
	last_attempt = now

	for _, source in ipairs(RATES_SOURCES) do
		local res, err = http.get(source.url, {
			headers = { ["Accept"] = "application/json" },
			timeout = 15,
			user_agent = "Mozilla/5.0 (Millennium steam-currency-converter)",
		})

		if not res then
			logger:error("rates request to " .. source.name .. " failed: " .. tostring(err))
		elseif res.status ~= 200 then
			logger:error("rates request to " .. source.name .. " returned status " .. tostring(res.status))
		else
			local ok, data = pcall(json.decode, res.body)
			if not ok or type(data) ~= "table" then
				logger:error("failed to parse rates JSON from " .. source.name)
			else
				local parsed = source.get_rates(data)
				local count = type(parsed) == "table" and count_rates(parsed) or 0
				if count > 1 and parsed.USD == 1 then
					rates = parsed
					rates_source = source.name
					fetched_at = os.time()
					logger:info("rates updated from " .. source.name .. ", " .. count .. " currencies")
					return true
				end
				logger:error("no rates in the answer of " .. source.name)
			end
		end
	end

	-- every source failed: stale rates are better than nothing
	return rates ~= nil
end

local function ensure_rates()
	if rates and (os.time() - fetched_at) < CACHE_TTL then
		return true
	end
	return fetch_rates()
end

---@ffi
--- Get exchange rate: how many units of to_currency per 1 unit of from_currency.
---@param from_currency string ISO 4217 code
---@param to_currency string ISO 4217 code
---@return number rate (0 = error)
function get_rate(from_currency, to_currency)
	if not valid_currency(from_currency) or not valid_currency(to_currency) then
		return 0
	end

	from_currency = from_currency:upper()
	to_currency = to_currency:upper()

	if from_currency == to_currency then
		return 1
	end

	if not ensure_rates() then
		return 0
	end

	local from = rates[from_currency]
	local to = rates[to_currency]

	if not valid_rate(from) or not valid_rate(to) then
		logger:error("missing rate for " .. from_currency .. " or " .. to_currency)
		return 0
	end

	local rate = to / from
	return valid_rate(rate) and rate or 0
end

---@ffi
--- Force-refresh the rates cache.
---@return boolean success
function refresh_rates()
	return fetch_rates(true)
end

---@ffi
--- Current plugin settings as a JSON string (for webkit).
---@return string
function get_settings()
	local ok, out = pcall(json.encode, {
		enabled = millennium.config.get("enabled"),
		targetCurrency = millennium.config.get("targetCurrency"),
		displayMode = millennium.config.get("displayMode"),
		steamPricing = millennium.config.get("steamPricing"),
	})
	if not ok then
		logger:error("get_settings encode failed: " .. tostring(out))
		return '{"enabled":true,"targetCurrency":"RUB","displayMode":"next","steamPricing":false}'
	end
	return out
end

---@ffi
--- Quick currency switch from webkit (Alt+C popup).
---@param target_currency string ISO 4217 code
---@return boolean success
function set_currency(target_currency)
	if not valid_currency(target_currency) then
		return false
	end
	millennium.config.set("targetCurrency", target_currency:upper())
	return true
end

---@ffi
--- Generic settings setter for the webkit quick panel.
---@param key string setting key (enabled / displayMode / targetCurrency)
---@param value any new value
---@return boolean success
function set_setting(key, value)
	local allowed = { enabled = "boolean", targetCurrency = "string", displayMode = "string" }
	local expected = allowed[key]
	if not expected or type(value) ~= expected then
		return false
	end
	if key == "displayMode" and value ~= "next" and value ~= "replace" then
		return false
	end
	if key == "targetCurrency" then
		return set_currency(value)
	end
	millennium.config.set(key, value)
	return true
end

---@ffi
--- Check GitHub for the latest release tag (CSP blocks webkit fetches).
--- Uses the releases page (HTML) instead of the REST API to avoid anonymous rate limits (60/h per IP).
---@return string latest version tag, empty string on failure
function check_updates()
	local res, err = http.get("https://github.com/ILASKERI/steam-currency-converter/releases/latest", {
		headers = { ["Accept"] = "text/html", ["User-Agent"] = "Mozilla/5.0 (Millennium steam-currency-converter)" },
		timeout = 10,
	})
	if not res then
		logger:error("check_updates: request failed: " .. tostring(err))
		return ""
	end
	if res.status ~= 200 then
		logger:error("check_updates: status " .. tostring(res.status))
		return ""
	end
	local body = type(res.body) == "string" and res.body or ""
	-- the page title is "<tag> · <repo>"; also /releases/tag/<tag> links appear in markup
	local tag = body:match("<title>([%w%.%-]+)%s+·") or body:match("/releases/tag/(v[%w%.%-]+)")
	if not tag or not tag:match("^v?%d+%.%d+%.%d+$") then
		logger:error("check_updates: could not parse tag from page (" .. #body .. " bytes)")
		return ""
	end
	tag = tag:gsub("^v", "")
	logger:info("check_updates: latest = " .. tag)
	return tag
end

logger:info("RPC functions registered")
