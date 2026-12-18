-- Run from the project root with fengari tests/rpc.lua.
local settings, requests = {}, 0
package.loaded.logger = { info = function() end, error = function() end }
package.loaded.millennium = { config = { set = function(k, v) settings[k] = v end } }
package.loaded.json = { decode = function(body) return body end }
package.loaded.http = { get = function(url)
	requests = requests + 1
	if url:find("github.com", 1, true) then
		return { status = 200, body = "<title>v1.3.2 · release</title>" }
	end
	if requests == 1 then
		return { status = 200, body = { rates = { USD = 1, RUB = -1 } } }
	end
	return { status = 200, body = { usd = { usd = 1, rub = 80, eur = math.huge, gbp = 0 } } }
end }

dofile("backend/rpc_functions.lua")
assert(self_update == nil)
assert(not set_currency("A\nB") and not set_setting("targetCurrency", "123"))
assert(set_setting("targetCurrency", "rub") and settings.targetCurrency == "RUB")
assert(get_rate("A\nB", "USD") == 0 and requests == 0)
assert(get_rate("USD", "RUB") == 80 and requests == 2)
assert(get_rate("RUB", "USD") == 1 / 80)
assert(get_rate("USD", "EUR") == 0 and get_rate("GBP", "USD") == 0)
assert(check_updates() == "1.3.2" and requests == 3)
print("RPC checks passed")
