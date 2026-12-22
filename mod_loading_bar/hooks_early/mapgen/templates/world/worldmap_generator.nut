::LoadingBar.HooksMod.hook("scripts/mapgen/templates/world/worldmap_generator", function(q) {
	q.m.LB_FillArguments <- null;	// The arguments that reached fill(), after the hooks of other mods changed them

	// Overwrite, because the world is generated over several frames in LB_fillSteps instead
	// world_state.LB_newCampaignSteps calls this once before those steps, so that the hooks of other mods on fill() still run
	// Hooks that apply their effect after __original() may now cause wrong behavior, because they run before the world exists: they find no terrain or settlements, and the steps may overwrite their changes
	q.fill = @() function( _rect, _properties, _pass = 1 )
	{
		this.m.LB_FillArguments = { Rect = _rect, Properties = _properties };
	}
});
