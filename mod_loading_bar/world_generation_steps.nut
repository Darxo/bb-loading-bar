// Defines all steps of a new campaign that the progress bar knows: their order, texts and default durations

// Steps of a new campaign, in the order they run. The progress bar shows how many of them are done
// IDs are yielded by world_state.LB_newCampaignSteps (and worldmap_generator.LB_fillSteps, which it passes on). Text is shown on the loading screen while that step runs
// IsPartOfAttempt: the step is repeated when a world is rejected. Each attempt starts with "buildLandAndSea"
// DefaultDuration: seconds the step took for one successful world, averaged over two test runs with Reforged and Hardened. Used until real durations are learned
// They are real measured values, even when close to 0. A minimum weight is only applied when the bar position is calculated
::LoadingBar.WorldGenerationSteps <- [
	{ ID = "prepareWorld", Text = "Preparing the world", DefaultDuration = 2.5 },	// Shown with the loading screen. Covers world_state.onInit, including the FirstWorldInit bucket of Modern Hooks
	{ ID = "buildLandAndSea", Text = "Shaping land and sea", IsPartOfAttempt = true, DefaultDuration = 0.5 },
	{ ID = "buildElevation", Text = "Raising hills and mountains", IsPartOfAttempt = true, DefaultDuration = 0.5 },
	{ ID = "buildTerrain", Text = "Laying out terrain", IsPartOfAttempt = true, DefaultDuration = 0.5 },
	{ ID = "defragmentTerrain", Text = "Smoothing terrain", IsPartOfAttempt = true, DefaultDuration = 0.5 },
	{ ID = "removeStraits", Text = "Removing straits", DefaultDuration = 1.5 },
	{ ID = "refineTerrain", Text = "Refining terrain", DefaultDuration = 1.5 },
	{ ID = "buildSettlements", Text = "Founding settlements", DefaultDuration = 1.0 },
	{ ID = "buildRoads", Text = "Building roads", DefaultDuration = 0.1 },
	{ ID = "refineSettlements", Text = "Refining settlements", DefaultDuration = 0.5 },
	{ ID = "guaranteeAllBuildingsInSettlements", Text = "Furnishing settlements", DefaultDuration = 0.01 },
	{ ID = "buildAdditionalRoads", Text = "Building additional roads", DefaultDuration = 0.01 },
	{ ID = "buildRoadSprites", Text = "Drawing roads", DefaultDuration = 0.05 },
	{ ID = "buildLabels", Text = "Dividing regions", DefaultDuration = 0.3 },
	{ ID = "buildAbandonedFortresses", Text = "Placing abandoned fortresses", DefaultDuration = 0.1 },
	{ ID = "createFactions", Text = "Creating factions", DefaultDuration = 1.0 },
	{ ID = "buildRoadAmbushSpots", Text = "Marking ambush spots", DefaultDuration = 0.3 },
	{ ID = "spawnPlayer", Text = "Gathering your company", DefaultDuration = 0.2 },	// Starting scenario and uncovering settlements
	{ ID = "runSimulation", Text = "Simulating the world", DefaultDuration = 5.0 },	// Including all hooks of other mods on it
	{ ID = "finishNewCampaign", Text = "Finishing the campaign", DefaultDuration = 0.1 },	// Rest of startNewCampaign, including all hooks of other mods on it
];

::LoadingBar.getWorldGenerationStep <- function( _stepID )
{
	foreach (step in ::LoadingBar.WorldGenerationSteps)
	{
		if (step.ID == _stepID) return step;
	}
	return null;
}
