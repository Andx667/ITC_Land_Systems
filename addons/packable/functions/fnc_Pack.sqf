#include "..\script_component.hpp"

/*
 * Author: ITC Addons Team
 * Packs a deployed item (e.g. a deployed drone/system) back into its
 * carryable item form. Shows a 5 second progress bar with a gesture
 * animation, then the machine that owns it replaces it with a ground weapon
 * holder containing one copy of its packed item classname
 * (itc_land_PacksTo, see FUNC(packed)). Stops if the item is gone or destroyed meanwhile.
 * Run on the client of the unit packing (it shows the ACE progress bar there).
 *
 * Arguments:
 * 0: Item/object to pack <OBJECT>
 * 1: Unit performing the packing <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_item, _caller] call itc_land_packable_fnc_Pack
 *
 * Public: Yes
 */

params [["_item", objNull, [objNull]], ["_caller", objNull, [objNull]]];

//get item to pack item to:
private _packed = (configOf _item >> "itc_land_PacksTo") call BIS_fnc_getCfgData;
private _displayName = (configOf _item >> "displayName") call BIS_fnc_getCfgData;
private _progtext = format [LLSTRING(Packing),_displayName];

//Pack Darter
[_caller, "MedicOther"] call ace_common_fnc_doGesture;
[
    5,
    [_caller,_item,_packed],
    {
        (_this select 0) params ["", "_item", "_packed"];
        // the owner packs it, so two players packing the same item at once get one item, not two
        [QGVAR(packed), [_item, _packed], _item] call CBA_fnc_targetEvent;
    },
    {},
    _progtext,
    {alive ((_this select 0) select 1)}
] call ace_common_fnc_progressBar;
