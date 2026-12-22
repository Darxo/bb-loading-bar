// Measures, learns and shows the progress of a new campaign
// The bar position of each step comes from its expected duration: the average of its last measured durations, kept between sessions

::LoadingBar.MinimumWeight <- 0.01;			// Even steps that take no time move the bar a visible bit
::LoadingBar.NumberOfMeasurements <- 10;		// Only the newest this many runs are averaged per step, so that old runs (e.g. before a PC upgrade) are forgotten

// Step ID -> array of its measured durations in seconds, one per run, oldest first. At most NumberOfMeasurements each. Kept between sessions with MSU PersistentData
::LoadingBar.MeasuredDurations <- ::LoadingBar.Mod.PersistentData.hasFile("MeasuredDurations") ? ::LoadingBar.Mod.PersistentData.readFile("MeasuredDurations") : {};

// The world generation that is running right now, or null
::LoadingBar.CurrentRun <- null;

// Expected duration of a step in seconds: the average of its measured durations, or its DefaultDuration while it was never measured
::LoadingBar.getExpectedDuration <- function( _step )
{
	if (!(_step.ID in ::LoadingBar.MeasuredDurations)) return _step.DefaultDuration;

	local measurements = ::LoadingBar.MeasuredDurations[_step.ID];
	local sum = 0.0;
	foreach (duration in measurements)
	{
		sum += duration;
	}
	return sum / measurements.len();
}

// Start measuring a new world generation. The bar positions are fixed for the whole run, so learning never moves the bar in the middle of a run
::LoadingBar.startWorldGeneration <- function()
{
	local positions = {};
	local totalWeight = 0.0;
	foreach (step in ::LoadingBar.WorldGenerationSteps)
	{
		positions[step.ID] <- totalWeight;
		totalWeight += ::Math.maxf(::LoadingBar.MinimumWeight, ::LoadingBar.getExpectedDuration(step));
	}

	foreach (stepID, position in positions)
	{
		positions[stepID] = position / totalWeight;
	}

	::LoadingBar.CurrentRun = {
		Positions = positions,	// Step ID -> position of the bar (0.0 - 1.0) while that step runs
		StepID = null,			// Step that is running right now
		StepStart = 0.0,		// ::Time.getExactTime() when StepID started
		Samples = {},			// Step ID -> { Sum, Count } of the durations measured in this run. Attempts can repeat a step
	};
}

// Show on the loading screen how far the world generation is, right before the step with the ID _stepID runs. This also ends the step before it
// _attempt: how many worlds were started so far, including the current one. Shown from the second attempt on, while one of its steps runs
::LoadingBar.showWorldGenerationProgress <- function( _stepID, _attempt = 1 )
{
	local step = ::LoadingBar.getWorldGenerationStep(_stepID);
	if (step == null)
	{
		::logWarning("LoadingBar: unknown world generation step '" + _stepID + "'");
		return;
	}

	if (::LoadingBar.CurrentRun == null) ::LoadingBar.startWorldGeneration();	// For a new campaign that was not started from the main menu
	::LoadingBar.finishCurrentStep();
	::LoadingBar.CurrentRun.StepID = _stepID;
	::LoadingBar.CurrentRun.StepStart = ::Time.getExactTime();

	local text = step.Text;
	if (_attempt > 1 && "IsPartOfAttempt" in step) text += " (attempt " + _attempt + ")";

	::LoadingScreen.m.JSHandle.asyncCall("lb_setProgress", {
		Progress = ::LoadingBar.CurrentRun.Positions[_stepID],
		Text = text,
	});
}

// Record how long the running step took
::LoadingBar.finishCurrentStep <- function()
{
	local run = ::LoadingBar.CurrentRun;
	if (run.StepID == null) return;

	if (!(run.StepID in run.Samples)) run.Samples[run.StepID] <- { Sum = 0.0, Count = 0 };
	run.Samples[run.StepID].Sum += ::Time.getExactTime() - run.StepStart;
	++run.Samples[run.StepID].Count;
	run.StepID = null;
}

// End the measurement once the new campaign is complete, and learn from it for the next world generation
::LoadingBar.finishWorldGeneration <- function()
{
	if (::LoadingBar.CurrentRun == null) return;
	::LoadingBar.finishCurrentStep();

	// The world is complete. The bar stays full while the loading screen fades out. This is the same frame in which the fade-out starts
	::LoadingScreen.m.JSHandle.asyncCall("lb_setProgress", {
		Progress = 1.0,
		Text = "Done",
	});

	local measured = ::LoadingBar.MeasuredDurations;
	foreach (stepID, sample in ::LoadingBar.CurrentRun.Samples)
	{
		// One measurement per run. Attempts that repeated the step in this run are averaged first
		if (!(stepID in measured)) measured[stepID] <- [];
		measured[stepID].push(sample.Sum / sample.Count);
		while (measured[stepID].len() > ::LoadingBar.NumberOfMeasurements)
		{
			measured[stepID].remove(0);
		}
		::logInfo("LoadingBar: '" + stepID + "' measured " + measured[stepID].top() + "s (" + sample.Count + "x), expected now " + ::LoadingBar.getExpectedDuration(::LoadingBar.getWorldGenerationStep(stepID)) + "s from " + measured[stepID].len() + " runs");
	}

	// Forget steps that no longer exist, e.g. "startNewCampaign" from older versions of this mod
	local unknownStepIDs = [];
	foreach (stepID, durations in measured)
	{
		if (::LoadingBar.getWorldGenerationStep(stepID) == null) unknownStepIDs.push(stepID);
	}
	foreach (stepID in unknownStepIDs)
	{
		delete measured[stepID];
	}

	::LoadingBar.Mod.PersistentData.createFile("MeasuredDurations", measured);
	::LoadingBar.CurrentRun = null;
}
