foreach (file in ::IO.enumerateFiles("ui/mods/mod_loading_bar/js_hooks"))
{
	::Hooks.registerJS(file + ".js");
}
::Hooks.registerCSS("ui/mods/mod_loading_bar/css/loading_screen.css");
