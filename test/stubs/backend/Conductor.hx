package backend;

typedef BPMChangeEvent = {stepTime:Int, songTime:Float, bpm:Float, ?stepCrochet:Float}

// stub de Psych 1.0 para las pruebas
class Conductor
{
	public static var bpm(default, set):Float = 100;
	public static var crochet:Float = 600;
	public static var stepCrochet:Float = 150;
	public static var songPosition:Float = 0;
	public static var offset:Float = 0;
	public static var bpmChangeMap:Array<BPMChangeEvent> = [];

	static function set_bpm(v:Float):Float
	{
		bpm = v;
		crochet = (60 / v) * 1000;
		stepCrochet = crochet / 4;
		return v;
	}
}
