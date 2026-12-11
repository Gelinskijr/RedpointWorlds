-- Luanti
-- Copyright (C) 2014 sapier
-- SPDX-License-Identifier: LGPL-2.1-or-later

MAIN_TAB_W = 15.5
MAIN_TAB_H = 7.1
TABHEADER_H = 0.85
GAMEBAR_H = 1.25
GAMEBAR_OFFSET_DESKTOP = 0.375
GAMEBAR_OFFSET_TOUCH = 0.15

local menupath = core.get_mainmenu_path()
local basepath = core.get_builtin_path()
defaulttexturedir = core.get_texturepath_share() .. DIR_DELIM .. "base" ..
					DIR_DELIM .. "pack" .. DIR_DELIM

dofile(basepath .. "common" .. DIR_DELIM .. "menu.lua")
dofile(basepath .. "common" .. DIR_DELIM .. "filterlist.lua")
dofile(basepath .. "fstk" .. DIR_DELIM .. "buttonbar.lua")
dofile(basepath .. "fstk" .. DIR_DELIM .. "dialog.lua")
dofile(basepath .. "fstk" .. DIR_DELIM .. "tabview.lua")
dofile(basepath .. "fstk" .. DIR_DELIM .. "ui.lua")
dofile(menupath .. DIR_DELIM .. "async.lua")
dofile(menupath .. DIR_DELIM .. "common.lua")
dofile(menupath .. DIR_DELIM .. "serverlistmgr.lua")
dofile(menupath .. DIR_DELIM .. "game_theme.lua")
dofile(menupath .. DIR_DELIM .. "content" .. DIR_DELIM .. "init.lua")

dofile(menupath .. DIR_DELIM .. "dlg_config_world.lua")
dofile(basepath .. "common" .. DIR_DELIM .. "settings" .. DIR_DELIM .. "init.lua")
dofile(menupath .. DIR_DELIM .. "dlg_confirm_exit.lua")
dofile(menupath .. DIR_DELIM .. "dlg_create_world.lua")
dofile(menupath .. DIR_DELIM .. "dlg_delete_content.lua")
dofile(menupath .. DIR_DELIM .. "dlg_delete_world.lua")
dofile(menupath .. DIR_DELIM .. "dlg_register.lua")
dofile(menupath .. DIR_DELIM .. "dlg_rename_modpack.lua")
dofile(menupath .. DIR_DELIM .. "dlg_version_info.lua")
dofile(menupath .. DIR_DELIM .. "dlg_reinstall_mtg.lua")
dofile(menupath .. DIR_DELIM .. "dlg_rebind_keys.lua")
dofile(menupath .. DIR_DELIM .. "dlg_clients_list.lua")
dofile(menupath .. DIR_DELIM .. "dlg_server_list_mods.lua")

local tabs = {
	content  = dofile(menupath .. DIR_DELIM .. "tab_content.lua"),
	about = dofile(menupath .. DIR_DELIM .. "tab_about.lua"),
	local_game = dofile(menupath .. DIR_DELIM .. "tab_local.lua"),
	play_online = dofile(menupath .. DIR_DELIM .. "tab_online.lua")
}

local function main_event_handler(tabview, event)
	if event == "MenuQuit" then
		local show_dialog = core.settings:get_bool("enable_esc_dialog")
		if not ui.childlist["mainmenu_quit_confirm"] and show_dialog then
			tabview:hide()
			local dlg = create_exit_dialog()
			dlg:set_parent(tabview)
			dlg:show()
		else
			core.close()
		end
		return true
	end
	return true
end

local function init_globals()
	-- Init gamedata
	gamedata.worldindex = 0

	menudata.worldlist = filterlist.create(
		core.get_worlds,
		compare_worlds,
		-- Unique id comparison function
		function(element, uid)
			return element.name == uid
		end,
		-- Filter function
		function(element, gameid)
			-- Keep in sync with the logic in pkgmgr.find_by_gameid
			local el_gameid = pkgmgr.normalize_game_id(element.gameid)
			if el_gameid == gameid then
				return true
			end
			local game = pkgmgr.find_by_gameid(el_gameid)
			if (not game or game.id ~= el_gameid)
					and pkgmgr.find_by_gameid(gameid).aliases[el_gameid] then
				return true
			end
			return false
		end
	)

	menudata.worldlist:add_sort_mechanism("alphabetic", sort_worlds_alphabetic)
	menudata.worldlist:set_sortmode("alphabetic")

	mm_game_theme.init()
	mm_game_theme.set_engine() -- This is just a fallback.

	-- Create main tabview
	local tv_main = tabview_create("maintab", {x = MAIN_TAB_W, y = MAIN_TAB_H}, {x = 0, y = 0})

	tv_main:set_autosave_tab(false)
	tv_main:add(tabs.local_game)
	tv_main:add(tabs.play_online)
	-- Content browser disabled
	tabs.about.caption = "Creditos"
	tv_main:add(tabs.about)

	
	tv_main:set_fixed_size(false)

	local last_tab = core.settings:get("maintab_LAST")
	if last_tab and last_tab ~= "content" and tv_main.current_tab ~= last_tab then
		tv_main:set_tab(last_tab)
	end

	tv_main:set_end_button({
		icon = defaulttexturedir .. "settings_btn.png",
		label = "CONFIGURACOES",
		name = "open_settings",
		on_click = function(tabview)
			local dlg = create_settings_dlg()
			dlg:set_parent(tabview)
			tabview:hide()
			dlg:show()
			return true
		end,
	})


local home
 home = dialog_create("redpoint_home", function()
 return table.concat({
 "formspec_version[6]size[15.5,8.5]real_coordinates[true]bgcolor[;neither]",
 "style_type[button;bgimg=" .. defaulttexturedir .. "rp_button_normal.png;bgimg_hovered=" .. defaulttexturedir .. "rp_button_hover.png;bgimg_pressed=" .. defaulttexturedir .. "rp_button_pressed.png;border=false;textcolor=#FFFFFF]",
 "image[1.65,0.45;12.2,2.44;" .. defaulttexturedir .. "rp_title.png]",
 "image[11.3,2.6;2.6,5.2;" .. defaulttexturedir .. "rp_character.png]",
 "button[4.15,3.0;6.8,0.9;rp_play;Jogar]",
 "button[4.15,4.05;6.8,0.9;rp_settings;Configurações]",
 "button[4.15,5.1;6.8,0.9;rp_credits;Créditos]",
 "button[4.15,6.15;6.8,0.9;rp_exit;Sair]",
 "label[0.25,8.15;Redpoint Games]label[13.1,8.15;Alpha 0.4]"
 }) end,
 function(self, fields)
 if fields.rp_play or fields.rp_credits then
 self:hide()
 tv_main:set_tab(fields.rp_play and "local" or "about")
 tv_main:show()
 return true
 elseif fields.rp_settings then
 self:hide()
 local dlg = create_settings_dlg()
 dlg:set_parent(self)
 dlg:show()
 return true
 elseif fields.rp_exit then core.close(); return true end
 end,
 function(event)
 if event == "DialogShow" then
 mm_game_theme.set_engine(true)
 core.set_background("background", defaulttexturedir .. "menu_background.png")
 return true
 elseif event == "MenuQuit" then core.close(); return true end
 return false
 end)
 tv_main:set_global_button_handler(function(tabview, fields)
 if fields.rp_back then tabview:hide(); home:show(); return true end
 end)
 tv_main:set_global_event_handler(function(tabview, event)
    if event == "MenuQuit" then
        tabview:hide()
        home:show()
        return true
    end
    return main_event_handler(tabview, event)
end)

ui.set_default("redpoint_home")
	home:show()
	ui.update()

	-- synchronous, chain parents to only show one at a time
	local parent = home
	parent = migrate_keybindings(parent)
	check_reinstall_mtg(parent)

	-- asynchronous, will only be shown if we're still on "maintab"
	-- Engine update check disabled
end

assert(os.execute == nil)
init_globals()
