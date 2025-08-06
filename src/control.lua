local function logic_on_player_selected_area(event, set_unlimited)
	local player = game.players[event.player_index]
	local item = event.item
	local entities = event.entities

	if not item == "ore-unlimited" then
		return
	end

	for _, entity in pairs(entities) do
		local function loop_body()
			if (not entity.valid) or not (entity.type == "resource") then
				return
			end

			-- Cannot figure out these ones
			if string.find(entity.name, "se-core-fragment", 1, true) then
				return
			end

			if set_unlimited and string.match(entity.name, "unlimited-") then
				return
			end

			if (not set_unlimited) and (not string.match(entity.name, "unlimited-")) then
				return
			end

			local cleanName = string.gsub(entity.name, "unlimited%-", "")
			local amount
			local initial_amount

			player.print(cleanName .. " - Processed!")

			if cleanName == "crude-oil" or cleanName == "sulfuric-acid-geyser" or cleanName == "fluorine-vent" then
				amount = entity.amount
				initial_amount = entity.initial_amount
			else
				if set_unlimited then
					-- Why one? because by default normal is 1, so amount 1 means 100% yield
					-- Wtf is initial_amount? A hack so we can store the real amount left without fucking up yield.
					amount = 1
					initial_amount = entity.amount
				else
					amount = entity.initial_amount
					initial_amount = nil
				end
			end

			local name
			if set_unlimited then
				name = "unlimited-" .. entity.name
			else
				name = cleanName
			end

			player.print(name)
			player.print(tostring(initial_amount))
			local new_entity = player.surface.create_entity({
				name = name,
				position = entity.position,
				amount = amount,
			})
			-- Why here? because create_entity does not respect us setting initial_amount
			if not (initial_amount == nil) then
				new_entity.initial_amount = initial_amount
			end
			entity.destroy()
		end
		loop_body()
	end
end

script.on_event(defines.events.on_player_selected_area, function(event)
	logic_on_player_selected_area(event, true)
end)

script.on_event(defines.events.on_player_alt_selected_area, function(event)
	logic_on_player_selected_area(event, false)
end)

script.on_event(defines.events.on_player_dropped_item, function(event)
	if event.entity ~= nil then
		if event.entity.stack ~= nil then
			if event.entity.stack.name == "ore-unlimited" then
				event.entity.stack.clear()
			end
		end
	end
end)
