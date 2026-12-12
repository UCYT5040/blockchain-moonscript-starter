client = require "client"
{ :await_promise, :format_error } = require "promises"

print_help = ->
	print "Commands:"
	print "  balance                     Show your currency balance"
	print "  send <peerId> <message>     Send an encrypted P2P message"
	print "  ping <peerId>               Send an encrypted P2P ping RPC"
	print "  pay <clientId> <amt> [note] Transfer currency to a client"
	print "  help                        Show this help message"
	print "  quit                        Exit the program"

trim = (input) ->
	return "" unless input
	(input\gsub("^%s+", "")\gsub("%s+$", ""))

split_tokens = (input) ->
	[token for token in input\gmatch "%S+"]

main = ->
	ok_connect, api_or_err = pcall client.connect
	unless ok_connect
		printError "Failed to connect: #{format_error api_or_err}"
		return

	api = api_or_err
	print "Connected on computer ##{os.computerID!}."

	api\onP2PMessage (src, payload) ->
		print string.format "\n[P2P %s] (%s) %s", tostring(src), tostring(payload.contentType), tostring(payload.content)

	api\onP2PRequest (src, action, params) ->
		if action == "ping"
			return {
				pong: true
				computerId: os.computerID!
			}
		print "\n[RPC #{src}] Unhandled action: #{action}"
		{
			ok: false
			error: "Unknown action: #{action}"
			receivedParams: params
		}

	run_repl = ->
		ok_init, init_bal = await_promise api\getBalance!
		if ok_init
			print "Balance: #{init_bal} currency"
		else
			print "Warning: could not fetch initial balance (#{init_bal})"

		print_help!

		while true
			write "> "
			line = trim read!
			continue if line == ""

			parts = split_tokens line
			cmd = string.lower parts[1]

			switch cmd
				when "quit", "exit"
					print "Goodbye!"
					return
				when "help"
					print_help!
				when "balance"
					ok, balance = await_promise api\getBalance!
					if ok
						print "Balance: #{balance} currency"
					else
						print "Error: #{balance}"
				when "send"
					peer_id = parts[2]
					message = table.concat parts, " ", 3
					if not peer_id or message == ""
						print "Usage: send <peerId> <message>"
					else
						ok, err = await_promise api\sendP2P peer_id, message
						if ok
							print "Sent message to #{peer_id}."
						else
							print "Error: #{err}"
				when "ping"
					peer_id = parts[2]
					unless peer_id
						print "Usage: ping <peerId>"
					else
						ok, res = await_promise api\requestP2P peer_id, "ping", { fromComputerId: os.computerID! }
						if ok
							if type(res) == "table" and res.pong
								print "Pong from #{peer_id} (computer ##{res.computerId or '?'})"
							else
								print "Ping response from #{peer_id}"
						else
							print "Error: #{res}"
				when "pay"
					target_id = parts[2]
					amount = tonumber(parts[3] or "")
					note = table.concat parts, " ", 4
					if not target_id or not amount or amount <= 0
						print "Usage: pay <clientId> <amount> [note]"
					else
						note_arg = if note ~= "" then note else nil
						ok, res = await_promise api\transfer target_id, amount, note_arg
						if not ok
							print "Error: #{res}"
						elseif type(res) == "table" and res.success
							print "Transferred #{amount} currency to #{target_id}."
						elseif type(res) == "table" and res.error
							print "Transfer failed: #{res.error}"
						else
							print "Transfer failed."
				else
					print "Unknown command \"#{cmd}\". Type \"help\" for a list of commands."

	parallel.waitForAny (-> api\listen!), run_repl

main!
