-- Shared display metadata and defaults. Only the server initializes profiles.
return table.freeze({
	StarterCash = 250,
	StarterRocket = "Pipwing",
	Rockets = table.freeze({
		Pipwing = table.freeze({ DisplayName = "Pipwing", Template = "Pipwing" }),
	}),
})
