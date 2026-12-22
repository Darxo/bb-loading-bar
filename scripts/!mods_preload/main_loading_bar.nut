::LoadingBar <- {
	ID = "mod_loading_bar",
	Name = "Loading Bar",
	Version = "0.1.0",
	GitHubURL = "https://github.com/Darxo/bb-loading-bar",
}

::LoadingBar.HooksMod <- ::Hooks.register(::LoadingBar.ID, ::LoadingBar.Version, ::LoadingBar.Name);
::LoadingBar.HooksMod.require([
	"mod_msu >= 1.3.0",	// PersistentData.createFile/readFile, to remember the learned step durations between sessions
]);

::LoadingBar.HooksMod.queue(">mod_msu", function() {
	::LoadingBar.Mod <- ::MSU.Class.Mod(::LoadingBar.ID, ::LoadingBar.Version, ::LoadingBar.Name);
	::LoadingBar.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHub, ::LoadingBar.GitHubURL);
	::LoadingBar.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHub);

	::include("mod_loading_bar/load");		// Load hooks
	::include("mod_loading_bar/ui/load");	// Load JS hooks
});

// Overwrites happen early, so that hooks of other mods on the same functions wrap around them
::LoadingBar.HooksMod.queue(function() {
	::includeFiles(::IO.enumerateFiles("mod_loading_bar/hooks_early"));
}, ::Hooks.QueueBucket.Early);

// The blocker on onUpdate/onRender/onKeyInput must wrap around the hooks of all other mods, so that none of them runs on a partly created world
::LoadingBar.HooksMod.queue(function() {
	::includeFiles(::IO.enumerateFiles("mod_loading_bar/hooks_last"));
}, ::Hooks.QueueBucket.Last);
