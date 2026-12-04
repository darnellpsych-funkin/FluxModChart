package modchart.engine;

import modchart.engine.modifiers.Modifier;
import modchart.engine.modifiers.ModifierGroup;

class StubReverse extends Modifier
{
	override public function render(curPos:modchart.backend.math.Vector3, params:modchart.backend.core.ModifierParameters)
	{
		curPos.y = 9999; // el puente tiene que cambiar todo
		return curPos;
	}
	override public function shouldRun(params) return true;
}

class PlayField
{
	public var modifiers:ModifierGroup;
	public var destroyed:Bool = false;
	public function new()
	{
		modifiers = new ModifierGroup(this);
		for (name in ['reverse', 'confusion', 'stealth', 'skew', 'zoom'])
			modifiers.addScriptedModifier(name, name == 'reverse' ? new StubReverse(this) : new Modifier(this));
	}
	public function destroy() destroyed = true;
}
