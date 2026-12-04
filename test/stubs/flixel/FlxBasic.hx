package flixel;

// stub para las pruebas (sin Flixel)
class FlxBasic
{
	public var exists:Bool = true;
	public var active:Bool = true;
	public var visible:Bool = true;
	public function new() {}
	public function update(elapsed:Float):Void {}
	public function draw():Void {}
	public function destroy():Void { exists = false; }
}
