#include "..\script_component.hpp"

/*
 * Author: ToadBall, Yax, VKing
 * Listbox selection-changed handler for the FCI mode selector. Disabled: it
 * does nothing, the switch between Manual and LFCS mode controls was removed.
 *
 * Arguments:
 * 0: Listbox control that triggered the event <Control>
 * 1: Selected listbox index <Number>
 *
 * Return Value:
 * None
 *
 * Example:
 * [(_this select 0), (_this select 1)] call itc_land_tablet_fnc_fcimode_onlblselchanged
 *
 * Public: No
 */

params [["_control", controlNull, [controlNull]], ["_index", 0, [0]]];
