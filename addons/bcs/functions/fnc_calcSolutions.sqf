#include "..\script_component.hpp"

/*
 * Author: ToadBall, Yax, VKing
 * Calculates a full battery fire-mission solution: derives each gun's
 * individual aim point from the sheaf pattern (parallel, converged, linear,
 * open or special/custom) selected in the engagement settings, and computes both a
 * battery-centre ballistic solution and a per-gun ballistic solution via
 * EFUNC(ballistics,calcShellTypeSolutions), which applies the round's aim height
 * and adds its fuze setting.
 *
 * Arguments:
 * 0: Guns in the battery <ARRAY> of [gun number <STRING>, position string <STRING>, position <ARRAY> (Position ASL), elevation <NUMBER>, direction (degrees) <NUMBER>, battery name <STRING>, linked vehicle <OBJECT> (optional)];
 *    a linked gun's solutions start at its muzzle and only include those its turret can lay
 * 1: Shell type <STRING> (CfgAmmo/CfgMagazines classname)
 * 2: Fire-mission target position <ARRAY> (Position ASL)
 * 3: Engagement settings <ARRAY> of [sheaf type <NUMBER> (0: Parallel, 1: Converged, 2: Linear, 3: Open, 4: Special), sheaf quick flag <NUMBER>/<BOOLEAN>, sheaf direction <NUMBER>, sheaf size <NUMBER>, shell type index <NUMBER>, magazine <STRING>]
 * 4: Battery type, whose elevation limits filter the battery solution and the hand-entered guns (default: "", no filter) <STRING>
 *
 * Return Value:
 * Battery and per-gun solutions <ARRAY> in the format [battery solution <ARRAY>, gun solutions <ARRAY> of [gun number <NUMBER>, gun solution <ARRAY>]]
 *
 * Example:
 * [_guns, _shellType, _targetPos, _engagement] call itc_land_bcs_fnc_calcSolutions
 *
 * Public: No
 */

params ["_guns", ["_shellType", ""], "_targetPos", "_engagement", ["_batteryType", ""]];
_engagement params ["_sheafType", "_sheafQuick", "_sheafDir", "_sheafSize","_shellTypeIndex",["_magazine", ""]];
// a mission saved without a valid target or ammunition (before the pages checked them) gets no solutions
if !(_targetPos isEqualTypeArray [0, 0, 0]) exitWith {[[], []]};
if (_shellType isEqualTo "" || {_magazine isEqualTo ""}) exitWith {[[], []]};

// the round's aim height (illumination) and fuze setting come with each solution (ballistics_fnc_calcShellTypeSolutions)
private _batteryPos = [_guns] call FUNC(getBatteryPosition);
// guns without a vehicle are held to the battery type's elevation limits (the widest of its vehicles)
private _batteryLimits = if (_batteryType == "") then {[]} else {[_batteryType] call FUNC(getBatteryElevationLimits)};
private _batterySolution = [_shellType, _batteryPos, _batteryPos # 2, 0, _targetPos, _targetPos # 2] call EFUNC(ballistics,calcShellTypeSolutions);
_batterySolution = [_batteryLimits, _batterySolution] call EFUNC(common,filterSolutionsByElevation);

private _gunTargets = [];
private _gunTargetLine = ((_batteryPos getDir _targetPos)/360*6400);
private _middleGun = ((count _guns) - 1) / 2; //the linear and open sheafs are centred on the target
switch (_sheafType) do { //0: Parralel, 1: Converged, 2: Linear, 3: Open, 4: Special
    case 0: { //Parralel
        {
            _x params ["_num", "_posStr", "_pos", "_elev", "_dir"];
            _gunTargets pushBack (_targetPos vectorAdd (_pos vectorDiff _batteryPos));
        }forEach _guns;
    };
    case 1: { //converged
        {
            _gunTargets pushBack _targetPos;
        }forEach _guns;
    };
    case 2: { //linear
        {_gunTargets pushBack ([_targetPos, _gunTargetLine, 0, (40 * (_forEachIndex - _middleGun)), 0] call FUNC(adjustGrid));}forEach _guns;
    };
    case 3: { //Open
        {_gunTargets pushBack ([_targetPos, _gunTargetLine, 0, (60 * (_forEachIndex - _middleGun)), 0] call FUNC(adjustGrid));}forEach _guns;
    };
    case 4: { //Open
        _sheafDir = if (_sheafQuick == 1) then [{_sheafDir},{_gunTargetLine}];
        private _widthPerGun = _sheafSize / (count _guns);
        private _halfSheaf = _sheafSize / 2;
        {
            private _offSet = ((_forEachIndex + 1) * _widthPerGun - (_widthPerGun / 2) - _halfSheaf);
            _gunTargets pushBack ([_targetPos, _sheafDir, 0, _offSet, 0] call FUNC(adjustGrid));
        }forEach _guns;
    };
};

private _gunSolutions = [];
{
    _x params ["_num", "_posStr", "_pos", "_elev", "_dir", "", ["_vehicle", objNull]];
    private _gunSolution = [_shellType, _pos, _pos # 2, _dir, (_gunTargets # _forEachIndex), (_gunTargets # _forEachIndex) # 2, _vehicle] call EFUNC(ballistics,calcShellTypeSolutions);
    _gunSolution = [[_batteryLimits, _vehicle] select !isNull _vehicle, _gunSolution] call EFUNC(common,filterSolutionsByElevation);
    _gunSolutions pushBack [_num, _gunSolution];
}forEach _guns;

[_batterySolution, _gunSolutions]
