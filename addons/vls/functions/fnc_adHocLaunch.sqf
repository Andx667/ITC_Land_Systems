#include "..\script_component.hpp"

/*
 * Author: ToadBall, Yax
 * Reads the ad-hoc target grid, elevation and impact-angle fields from the VLS ad-hoc
 * targeting dialog, converts the grid to a world position, stores the resulting target
 * data on the current vehicle, then fires the currently selected weapon at it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [_this] call itc_land_vls_fnc_adHocLaunch
 *
 * Public: No
 */

private _vehicle = [] call EFUNC(common,getCurVehicle);

([_vehicle] call FUNC(readAdHocTarget)) params ["_targetGrid", "_targetElev", "_targetPos"];
if (_targetPos isEqualTo []) exitWith {};

private _targetAngl = _vehicle getVariable [QGVAR(adHocData_angl),[1,"45"]];

_vehicle setVariable [QGVAR(targetAngl),  parseNumber (_targetAngl # 1), true];

_vehicle setVariable [QGVAR(targetPos), _targetPos, true];

_vehicle fire (currentWeapon _vehicle);
