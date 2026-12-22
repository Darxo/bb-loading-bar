::LoadingBar.HooksMod.hook("scripts/states/world_state", function(q) {
	q.m.LB_NewCampaignGenerator <- null;	// Squirrel generator that creates a new campaign (see LB_newCampaignSteps), one step per resume
	q.m.LB_WorldmapAttempt <- 0;		// How many worlds were started so far. A rejected world starts a new attempt

	// For a new campaign, generate the world map over several frames before startNewCampaign is called. Loading a save stays vanilla
	q.init = @(__original) function()
	{
		if (this.m.CampaignToLoadFileName != null) return __original();

		this.initOptions();

		// Beginning of vanilla startNewCampaign up to the random seed. Everything after it runs over several frames in LB_newCampaignSteps. LB_advanceGeneration then also does the rest of vanilla init()
		this.setAutoPause(true);
		::Time.setVirtualTime(0);
		this.m.IsRunningUpdatesWhilePaused = true;
		this.setPause(true);
		this.m.LB_NewCampaignGenerator = this.LB_newCampaignSteps();
		this.LB_scheduleGenerationStep();
	}

	// Overwrite, because everything up to and including runSimulation now happens beforehand, over several frames in LB_newCampaignSteps
	// Hooks of other mods on startNewCampaign still wrap around this. Their code before __original() now runs after the simulation, their code after it runs at the same time as in vanilla
	q.startNewCampaign = @() function()
	{
		this.m.CampaignSettings = null;
		this.setupWeather();
		::Math.seedRandom(::Time.getRealTime());

		if (::Const.DLC.Unhold)
		{
			::World.Flags.set("IsUnholdCampaign", true);
		}

		if (::Const.DLC.Wildmen)
		{
			::World.Flags.set("IsWildmenCampaign", true);
		}

		if (::Const.DLC.Desert)
		{
			::World.Flags.set("IsDesertCampaign", true);
		}
	}

// New Functions
	// Generator for a new campaign: vanilla startNewCampaign from the random seed up to and including runSimulation. Yields the ID of each step right before it runs
	// Everything that uses the seeded random state runs here, in the same order as in vanilla. Every function is called with all hooks of other mods on it
	// The seed is set here and not in init(), so that nothing between init() and the first step (rest of onInit, the FirstWorldInit bucket of Modern Hooks) can use up seeded random numbers
	q.LB_newCampaignSteps <- function()
	{
		::Math.seedRandomString(this.m.CampaignSettings.Seed);
		local worldmap = ::MapGen.get("world.worldmap_generator");
		local rect = {X = 0, Y = 0, W = worldmap.getMinX(), H = worldmap.getMinY()};
		::World.resizeScene(rect.W, rect.H);

		// Legends only applies its world settings in its fill() hook while this flag is set. Its own hook on startNewCampaign sets it too late for us
		if (::Hooks.hasMod("mod_legends")) ::Legends.IsStartingNewCampaign = true;

		// Runs only the hooks of other mods on fill(): their code before __original() at the right time, their code after it before the world exists
		worldmap.m.LB_FillArguments = null;
		worldmap.fill(rect, null);

		// null: another mod replaced fill() completely and has already generated the world
		local fillArguments = worldmap.m.LB_FillArguments;
		if (fillArguments != null)
		{
			foreach (step in worldmap.LB_fillSteps(fillArguments.Rect, fillArguments.Properties))
			{
				yield step;
			}
		}

		yield "createFactions";
		this.m.Assets.init();
		::World.FactionManager.createFactions();

		yield "buildRoadAmbushSpots";
		::World.EntityManager.buildRoadAmbushSpots();

		yield "spawnPlayer";
		::Math.seedRandomString(this.m.CampaignSettings.Seed);

		if (this.m.CampaignSettings != null)
		{
			this.m.Assets.setCampaignSettings(this.m.CampaignSettings);
			this.m.CampaignSettings.StartingScenario.onSpawnPlayer();
			this.m.CampaignSettings.StartingScenario.onInit();
			::World.uncoverFogOfWar(this.getPlayer().getTile().Pos, 900.0);
		}

		::World.FactionManager.uncoverSettlements(this.m.CampaignSettings.ExplorationMode);

		// This is often the longest step, and the bar stands still during it
		// We tried splitting it into 10 calls with a tenth of the cycles each, but scrapped that idea:
		//	- Hooks of other mods on runSimulation then ran 10 times. For some mods that changes which world a seed creates
		//	- The first call still took about 80% of the time, because almost all camps and legendary locations are placed within the first 100 cycles
		yield "runSimulation";
		::World.FactionManager.runSimulation();

		yield "finishNewCampaign";
	}

	// Schedule the next resume of LB_WorldmapGenerator. A real time event runs on the main thread and fires in the next frame, so that the screen renders in between
	q.LB_scheduleGenerationStep <- function()
	{
		::Time.scheduleEvent(::TimeUnit.Real, 1, this.LB_advanceGeneration.bindenv(this), null);
	}

	// Called by a scheduled event once per frame, while a new campaign is being generated
	q.LB_advanceGeneration <- function( _data )
	{
		local start = ::Time.getExactTime();
		::LoadingBar.IsDeferringEvents = true;
		local step = resume this.m.LB_NewCampaignGenerator;
		::LoadingBar.IsDeferringEvents = false;
		if (step != null)
		{
			if (step == "buildLandAndSea") ++this.m.LB_WorldmapAttempt;
			::LoadingBar.showWorldGenerationProgress(step, this.m.LB_WorldmapAttempt);
			this.LB_scheduleGenerationStep();
			return;
		}
		this.m.LB_NewCampaignGenerator = null;

		// All steps are done. Only the rest of startNewCampaign is left, which also runs all hooks of other mods on it
		this.startNewCampaign();
		::LoadingBar.scheduleDeferredEvents();
		::LoadingBar.finishWorldGeneration();

		// Rest of vanilla init()
		::Root.setBackgroundTaskCallback(this.onProcessInThread.bindenv(this));
		this.show();
	}
});
