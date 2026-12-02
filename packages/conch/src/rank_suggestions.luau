local levenshtein_distance = require "./levenshtein_distance"

export type Suggestion = {
	read display: string,
	read text: string?,
	read alias_of: string?,
}

type Ranked<T> = {
	suggestion: T,
	score: number,
	prefix: boolean,
}

--[=[
Filters suggestions to those whose display or text contains the input, then
orders them by prefix matches first, edit distance, and canonical names before
aliases. An alias is hidden when the command it aliases is also listed.
]=]
local function rank_suggestions<T>(
	input: string,
	suggestions: { T & Suggestion }
): { T & Suggestion }
	local needle = string.lower(input)
	needle = string.gsub(needle, `["'](.*)`, "%1", 1)
	needle = string.gsub(needle, "^%s", "")

	local ranked: { Ranked<T & Suggestion> } = {}
	local matched_names = {}

	local function consider(entry: Ranked<T & Suggestion>, candidate: string?)
		if not candidate then return end
		local lowered = string.lower(candidate)
		local start = string.find(lowered, needle, 1, true)
		if not start then return end

		entry.score =
			math.min(entry.score, (levenshtein_distance(lowered, needle)))
		entry.prefix = entry.prefix or start == 1
	end

	for _, suggestion in suggestions do
		local entry =
			{ suggestion = suggestion, score = math.huge, prefix = false }
		consider(entry, suggestion.display)
		consider(entry, suggestion.text)
		if entry.score == math.huge then continue end

		matched_names[suggestion.display] = true
		table.insert(ranked, entry)
	end

	table.sort(ranked, function(a, b)
		-- every suggestion contains the input, so the distance alone would
		-- only rank them by length
		if a.prefix ~= b.prefix then return a.prefix end
		if a.score ~= b.score then return a.score < b.score end
		-- prefer the canonical name over an alias
		return a.suggestion.alias_of == nil and b.suggestion.alias_of ~= nil
	end)

	local result = {}
	for _, entry in ranked do
		-- hide aliases when the command they alias is already listed
		local alias_of = entry.suggestion.alias_of
		if alias_of and matched_names[alias_of] then continue end
		table.insert(result, entry.suggestion)
	end
	return result
end

return rank_suggestions
