package flixel.math;

// stub para las pruebas: las mismas cuentas que flixel.math.FlxMath de Flixel 5.6.1 (HaxeFlixel, licencia MIT)
class FlxMath
{
	public static inline function bound(value:Float, ?min:Float, ?max:Float):Float
	{
		var lower:Float = (min != null && value < min) ? min : value;
		return (max != null && lower > max) ? max : lower;
	}
	public static inline function lerp(a:Float, b:Float, ratio:Float):Float
		return a + ratio * (b - a);
	public static function remapToRange(value:Float, start1:Float, stop1:Float, start2:Float, stop2:Float):Float
		return start2 + (value - start1) * ((stop2 - start2) / (stop1 - start1));
	public static inline function fastSin(n:Float):Float
	{
		n *= 0.3183098862;
		if (n > 1)
			n -= (Math.ceil(n) >> 1) << 1;
		else if (n < -1)
			n += (Math.ceil(-n) >> 1) << 1;
		if (n > 0)
			return n * (3.1 + n * (0.5 + n * (-7.2 + n * 3.6)));
		else
			return n * (3.1 - n * (0.5 + n * (7.2 + n * 3.6)));
	}
	public static inline function fastCos(n:Float):Float
		return fastSin(n + 1.570796327);
}
