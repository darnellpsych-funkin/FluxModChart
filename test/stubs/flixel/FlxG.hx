package flixel;

class FlxG
{
	public static var width:Int = 1280;
	public static var height:Int = 720;
	public static var random:StubRandom = new StubRandom();
}

class StubRandom
{
	var seed:Int = 1234;
	public function new() {}
	public function int(min:Int = 0, max:Int = 2147483647):Int
	{
		seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
		return min + (seed % (max - min + 1));
	}
}
