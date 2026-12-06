-- see https://rmpc.mierak.dev/rmpcd/

local config = {
	address = "127.0.0.1:6600",
	mpris = true,
}

local secrets_path = "/home/ashley/.config/lastfm.txt"

---@param body string body of the notification
local function notify_err(body)
	process.spawn({
		"notify-send",
		"--app-name=rmpcd",
		"Error",
		body,
	})
end

if fs.exists(secrets_path) then
	local file = fs.read_str(secrets_path)
	if file == nil then
		local err_text = "Could not read secrets file. Please make sure rmpcd has sufficient access permissions"
		log.error(err_text)
		notify_err(err_text)
		return
	end
	local api_key, shared_secret = file:match("([^\n]+)\n([^\n]+)")

	rmpcd.install({ url = "https://github.com/rmpc-org/rmpcd-lastfm.git" }):setup({
		api_key = api_key,
		shared_secret = shared_secret,
		update_now_playing = true,
	})
else
	local err_text = "LastFM secrets file does not exist. Please create ~/.config/lastfm.txt and enter your credentials"
	log.error(err_text)
	notify_err(err_text)
end

return config
