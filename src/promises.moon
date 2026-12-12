format_error = (err) ->
	return err if type(err) == "string"
	if type(err) == "table" and type(err.message) == "string"
		return err.message
	tostring err

await_promise = (promise, timeout_seconds = 10) ->
	done = false
	ok = false
	result = "Request timed out"

	on_fulfilled = (_, value) ->
		ok = true
		result = value
		done = true

	on_rejected = (_, err) ->
		ok = false
		result = format_error err
		done = true

	(promise["then"]) promise, on_fulfilled, on_rejected

	deadline = os.clock! + timeout_seconds
	while not done and os.clock! < deadline
		os.sleep 0.05

	ok, result

{ :format_error, :await_promise }
