package modchart.engine.modifiers;

import modchart.backend.core.ModifierParameters;
import modchart.backend.core.VisualParameters;
import modchart.backend.math.Vector3;
import modchart.engine.PlayField;

// stub de FunkinModchart 1.2.5
class Modifier
{
	private var pf:PlayField;
	public function new(pf:PlayField) this.pf = pf;
	public function render(curPos:Vector3, params:ModifierParameters):Vector3 return curPos;
	public function visuals(data:VisualParameters, params:ModifierParameters):VisualParameters return data;
	public function shouldRun(params:ModifierParameters):Bool return false;
}
