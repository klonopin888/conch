export type SnapshotPacket = {
	id: string,
	version: number,
	snapshot: unknown,
}

export type Subscriber = (snapshot: unknown, version: number) -> ()

type Entry = {
	version: number,
	snapshot: unknown,
}

local entries: { [string]: Entry } = {}
local subscribers: { [string]: { [Subscriber]: boolean } } = {}

local function notify(id: string, entry: Entry)
	local channelSubscribers = subscribers[id]
	if channelSubscribers == nil then return end

	for callback in channelSubscribers do
		local ok, reason = pcall(callback, entry.snapshot, entry.version)
		if not ok then
			warn(`metadata subscriber for "{id}" failed: {tostring(reason)}`)
		end
	end
end

local function apply(packet: SnapshotPacket): boolean
	if typeof(packet.id) ~= "string" or packet.id == "" then return false end
	if
		typeof(packet.version) ~= "number"
		or packet.version < 1
		or packet.version % 1 ~= 0
	then
		return false
	end

	local current = entries[packet.id]
	if current and packet.version <= current.version then return false end

	local entry = {
		version = packet.version,
		snapshot = packet.snapshot,
	}
	entries[packet.id] = entry
	notify(packet.id, entry)
	return true
end

local function replace(id: string, snapshot: unknown): SnapshotPacket
	assert(
		typeof(id) == "string" and id ~= "",
		"metadata channel id must be a non-empty string"
	)

	local current = entries[id]
	local packet = {
		id = id,
		version = if current then current.version + 1 else 1,
		snapshot = snapshot,
	}
	apply(packet)
	return packet
end

local function get(id: string): (unknown?, number?)
	local entry = entries[id]
	if entry == nil then return nil, nil end
	return entry.snapshot, entry.version
end

local function subscribe(id: string, callback: Subscriber): () -> ()
	assert(
		typeof(id) == "string" and id ~= "",
		"metadata channel id must be a non-empty string"
	)
	assert(
		typeof(callback) == "function",
		"metadata subscriber must be a function"
	)

	local channelSubscribers = subscribers[id]
	if channelSubscribers == nil then
		channelSubscribers = {}
		subscribers[id] = channelSubscribers
	end
	channelSubscribers[callback] = true

	local current = entries[id]
	if current then callback(current.snapshot, current.version) end

	local connected = true
	return function()
		if not connected then return end
		connected = false
		channelSubscribers[callback] = nil
	end
end

local function packets(): { SnapshotPacket }
	local result = {}
	for id, entry in entries do
		table.insert(result, {
			id = id,
			version = entry.version,
			snapshot = entry.snapshot,
		})
	end
	table.sort(result, function(a, b) return a.id < b.id end)
	return result
end

return {
	apply = apply,
	get = get,
	packets = packets,
	replace = replace,
	subscribe = subscribe,
}
