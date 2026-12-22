::LoadingBar.HooksMod.hook("scripts/states/world_state", function(q) {
	q.onUpdate = @(__original) function()
	{
		if (this.m.LB_NewCampaignGenerator != null) return;	// The world is not ready yet
		return __original();
	}

	q.onRender = @(__original) function()
	{
		if (this.m.LB_NewCampaignGenerator != null) return;
		return __original();
	}

	// MSU keybinds (e.g. quicksave on F5) run before vanilla's isInLoadingScreen() check, so they would act on a partly created world
	// true = the key is handled, like vanilla returns while a loading screen is shown
	q.onKeyInput = @(__original) function( _key )
	{
		if (this.m.LB_NewCampaignGenerator != null) return true;
		return __original(_key);
	}
});
