package states;

typedef StubSong = {song:String, speed:Float, bpm:Float}

class StubStrum
{
	public var x:Float;
	public var y:Float;
	public var width:Float = 110;
	public var height:Float = 112;
	public function new(x:Float, y:Float) { this.x = x; this.y = y; }
}

class StubGroup
{
	public var members:Array<Dynamic> = [];
	public var length(default, null):Int = 0; // como en FlxTypedGroup: un campo de verdad
	public function new() {}
	public function add(o:Dynamic) { members.push(o); length = members.length; return o; }
}

// stub de Psych 1.0 para las pruebas
class PlayState
{
	public static var instance:PlayState = null;
	public static var SONG:StubSong = null;
	public static var isPixelStage:Bool = false;
	public static var daPixelZoom:Float = 6;

	public var songSpeed:Float = 1;
	public var playbackRate:Float = 1;
	public var strumLineNotes:StubGroup = new StubGroup();
	public var playerStrums:StubGroup = new StubGroup();
	public var opponentStrums:StubGroup = new StubGroup();
	public var notes:StubGroup = new StubGroup();
	public var noteGroup:Dynamic = {};
	public var members:Array<Dynamic> = [];
	public var calls:Array<String> = [];
	public var debugTexts:Array<String> = [];

	public function new()
	{
		instance = this;
		members.push(noteGroup);
	}

	/** Crea las flechas como Psych 4K: oponente 0-3 y jugador 4-7. */
	public function makeStrums(keys:Int = 4, downScroll:Bool = false)
	{
		var y = downScroll ? 720 - 150 : 50;
		for (player in 0...2)
			for (i in 0...keys)
			{
				var s = new StubStrum(42 + 50 + 112 * i + 640 * player, y);
				strumLineNotes.add(s);
				(player == 1 ? playerStrums : opponentStrums).add(s);
			}
	}

	public function add(o:Dynamic) { members.push(o); return o; }
	public function insert(i:Int, o:Dynamic) { members.insert(i, o); return o; }
	public function callOnScripts(name:String, args:Array<Dynamic>):Dynamic { calls.push(name + ' ' + Std.string(args)); return null; }
	public function addTextToDebug(text:String, color:Int) debugTexts.push(text);
}
