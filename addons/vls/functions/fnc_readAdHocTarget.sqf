#include "..\script_component.hpp"

/*
 * Author: ITC Addons Team
 * Reads the ad-hoc target grid and elevation from the VLS dialog's edit boxes, remembers them
 * on the vehicle and converts them to a world position. Tells the player if the grid is not valid.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * [grid, elevation in meters MSL, world position (empty if the grid is not valid)] <ARRAY>
 *
 * Example:
 * [_vehicle] call itc_land_vls_fnc_readAdHocTarget
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];

private _targetGrid = ctrlText 4106;
_vehicle setVariable [QGVAR(adHocData_grid), _targetGrid, true];

private _targetElev = parseNumber (ctrlText 4108);
_vehicle setVariable [QGVAR(adHocData_elev), _targetElev, true];

if !(_targetGrid regexMatch GRID_REGEX) exitWith {
    [LLSTRING(InvalidGrid)] call ace_common_fnc_displayTextStructured;
    [_targetGrid, _targetElev, []]
};

[_targetGrid, _targetElev, [_targetGrid, _targetElev] call EFUNC(common,gridToPos)]
