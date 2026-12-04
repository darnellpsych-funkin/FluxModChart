package modchart.engine.modifiers;

import haxe.ds.StringMap;
import haxe.ds.Vector;
import modchart.backend.core.ModifierParameters;
import modchart.backend.core.VisualParameters;
import modchart.backend.math.Vector3;
import modchart.engine.PlayField;

// stub de FunkinModchart 1.2.5: la misma lista ordenada y el mismo getPath (con su perspectiva)
final class ModifierGroup
{
	public var modifiers(default, never):StringMap<Modifier> = new StringMap();
	public var playfield:PlayField;

	@:noCompletion private var __sortedModifiers:Vector<Modifier> = new Vector<Modifier>(32);
	@:noCompletion private var __modifierCount:Int = 0;
	@:noCompletion private var __sortedIDs:Vector<String> = new Vector<String>(32);
	@:noCompletion private var __idCount:Int = 0;

	public function new(playfield:PlayField) this.playfield = playfield;

	public inline function addScriptedModifier(name:String, instance:Modifier)
		__addModifier(name, instance);

	inline private function __addModifier(name:String, modifier:Modifier)
	{
		modifiers.set(name, modifier);
		@:privateAccess modifier.pf = playfield;
		__sortedIDs[__idCount++] = name;
		__sortedModifiers[__modifierCount++] = modifier;
	}

	public function ids():Array<String>
		return [for (i in 0...__idCount) __sortedIDs[i]];

	public function getPath(pos:Vector3, songTime:Float, hitTime:Float, distance:Float, lane:Int, player:Int, isTap:Bool):{pos:Vector3, visuals:VisualParameters}
	{
		var visuals:VisualParameters = {};
		final args:ModifierParameters = {songTime: songTime, curBeat: 0, hitTime: hitTime, distance: distance, lane: lane, player: player, isTapArrow: isTap};
		for (i in 0...__modifierCount)
		{
			final mod = __sortedModifiers[i];
			if (!mod.shouldRun(args))
				continue;
			pos = mod.render(pos, args);
			visuals = mod.visuals(visuals, args);
		}
		// FunkinModchart: z * 0.001 * Z_SCALE y la perspectiva de View3D (FOV 90, near 0, far 1)
		pos.z *= 0.001;
		var ox = 1280 * 0.5, oy = 720 * 0.5;
		var tx = pos.x - ox, ty = pos.y - oy;
		var projectedZ = -1 * Math.min(pos.z - 1, 0) + 0;
		var f = Math.tan(Math.PI / 4) / projectedZ;
		return {pos: new Vector3(tx * f + ox, ty * f + oy, projectedZ), visuals: visuals};
	}
}
