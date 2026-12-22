::LoadingBar.HooksMod.hook("scripts/states/main_menu_state", function(q) {
	// Before the world generation starts, the game freezes while the world state is initialized (world_state.onInit, including the FirstWorldInit bucket of Modern Hooks)
	// So the progress bar is shown right away, together with the loading screen
	q.campaign_menu_module_onStartPressed = @(__original) function( _settings )
	{
		__original(_settings);
		::LoadingBar.startWorldGeneration();
		::LoadingBar.showWorldGenerationProgress("prepareWorld");
	}
});
