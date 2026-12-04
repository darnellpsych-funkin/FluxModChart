package flixel.math;

class FlxAngle
{
	public static var TO_RAD(get, never):Float;
	public static var TO_DEG(get, never):Float;
	static inline function get_TO_RAD():Float return Math.PI / 180;
	static inline function get_TO_DEG():Float return 180 / Math.PI;
}
