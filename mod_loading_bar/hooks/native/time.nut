// In vanilla a new campaign is created within a single frame, and some mods rely on that.
// For example Modular Vanilla schedules an event for the next frame
//	whenever a world entity is spawned, expecting the origin to exist by then.
// So while the world is generated over several frames, events scheduled during a generation step are held back,
// and only scheduled once the new campaign is complete (see world_state.LB_advanceGeneration), so they fire in the next frame just like in vanilla
::LoadingBar.IsDeferringEvents <- false;
::LoadingBar.DeferredEvents <- [];

local scheduleEvent = ::Time.scheduleEvent;
::Time.scheduleEvent = function( _timeUnit, _time, _function, _data )
{
	if (!::LoadingBar.IsDeferringEvents) return scheduleEvent(_timeUnit, _time, _function, _data);

	::LoadingBar.DeferredEvents.push({
		TimeUnit = _timeUnit,
		Time = _time,
		Function = _function,
		Data = _data,
	});
}

::LoadingBar.scheduleDeferredEvents <- function()
{
	foreach (event in ::LoadingBar.DeferredEvents)
	{
		scheduleEvent(event.TimeUnit, event.Time, event.Function, event.Data);
	}
	::LoadingBar.DeferredEvents.clear();
}
