#include "..\script_component.hpp"

/*
 * Author: Andx
 * Handles the packed event on the machine that owns a deployed item: replaces it with a ground
 * weapon holder containing its packed item. Does nothing if the item is already gone, so an item
 * two players pack at the same time is only packed once.
 *
 * Arguments:
 * 0: Item/object to pack <OBJECT>
 * 1: Packed item classname <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_item, "ITC_Land_B_UAV_Packed"] call itc_land_packable_fnc_packed
 *
 * Public: No
 */

params [["_item", objNull, [objNull]], ["_packed", "", [""]]];
if (!alive _item) exitWith {};

private _pos = getPosATL _item;
deleteVehicle _item;
private _holder = createVehicle ["GroundWeaponHolder", _pos, [], 0, "CAN_COLLIDE"];
_holder addItemCargoGlobal [_packed, 1];
