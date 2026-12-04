package flixel.tweens;

// eases estándar (Penner) para las pruebas
class FlxEase
{
	public static function linear(t:Float):Float return t;
	public static function quadIn(t:Float):Float return t * t;
	public static function quadOut(t:Float):Float return -t * (t - 2);
	public static function quadInOut(t:Float):Float return t <= .5 ? t * t * 2 : 1 - (--t) * t * 2;
	public static function cubeIn(t:Float):Float return t * t * t;
	public static function cubeOut(t:Float):Float return 1 + (--t) * t * t;
	public static function cubeInOut(t:Float):Float return t <= .5 ? t * t * t * 4 : 1 + (--t) * t * t * 4;
	public static function quartIn(t:Float):Float return t * t * t * t;
	public static function quartOut(t:Float):Float return 1 - (t -= 1) * t * t * t;
	public static function quartInOut(t:Float):Float return t <= .5 ? t * t * t * t * 8 : (1 - (t = t * 2 - 2) * t * t * t) / 2 + .5;
	public static function quintIn(t:Float):Float return t * t * t * t * t;
	public static function quintOut(t:Float):Float return (t = t - 1) * t * t * t * t + 1;
	public static function quintInOut(t:Float):Float return ((t *= 2) < 1) ? (t * t * t * t * t) / 2 : ((t -= 2) * t * t * t * t + 2) / 2;
	public static function sineIn(t:Float):Float return -Math.cos(Math.PI / 2 * t) + 1;
	public static function sineOut(t:Float):Float return Math.sin(Math.PI / 2 * t);
	public static function sineInOut(t:Float):Float return -Math.cos(Math.PI * t) / 2 + .5;
	public static function circIn(t:Float):Float return -(Math.sqrt(1 - t * t) - 1);
	public static function circOut(t:Float):Float return Math.sqrt(1 - (t - 1) * (t - 1));
	public static function circInOut(t:Float):Float return t <= .5 ? (Math.sqrt(1 - t * t * 4) - 1) / -2 : (Math.sqrt(1 - (t * 2 - 2) * (t * 2 - 2)) + 1) / 2;
	public static function expoIn(t:Float):Float return Math.pow(2, 10 * (t - 1));
	public static function expoOut(t:Float):Float return -Math.pow(2, -10 * t) + 1;
	public static function expoInOut(t:Float):Float return t < .5 ? Math.pow(2, 10 * (t * 2 - 1)) / 2 : (-Math.pow(2, -10 * (t * 2 - 1)) + 2) / 2;
	public static function backIn(t:Float):Float return t * t * (2.70158 * t - 1.70158);
	public static function backOut(t:Float):Float return 1 - (--t) * (t) * (-2.70158 * t - 1.70158);
	public static function backInOut(t:Float):Float
	{
		t *= 2;
		if (t < 1) return t * t * (2.70158 * t - 1.70158) / 2;
		t--;
		return (1 - (--t) * (t) * (-2.70158 * t - 1.70158)) / 2 + .5;
	}
	public static function bounceOut(t:Float):Float
	{
		if (t < 1 / 2.75) return 7.5625 * t * t;
		if (t < 2 / 2.75) return 7.5625 * (t -= 1.5 / 2.75) * t + .75;
		if (t < 2.5 / 2.75) return 7.5625 * (t -= 2.25 / 2.75) * t + .9375;
		return 7.5625 * (t -= 2.625 / 2.75) * t + .984375;
	}
	public static function bounceIn(t:Float):Float return 1 - bounceOut(1 - t);
	public static function bounceInOut(t:Float):Float return t < .5 ? (1 - bounceOut(1 - t * 2)) / 2 : (1 + bounceOut(t * 2 - 1)) / 2;
	public static function elasticIn(t:Float):Float return -(Math.pow(2, 10 * (t -= 1)) * Math.sin((t - (0.4 / (2 * Math.PI) * Math.asin(1))) * (2 * Math.PI) / 0.4));
	public static function elasticOut(t:Float):Float return Math.pow(2, -10 * t) * Math.sin((t - (0.4 / (2 * Math.PI) * Math.asin(1))) * (2 * Math.PI) / 0.4) + 1;
	public static function elasticInOut(t:Float):Float return t < .5 ? elasticIn(t * 2) / 2 : elasticOut(t * 2 - 1) / 2 + .5;
	public static function smoothStepIn(t:Float):Float return 2 * smoothStepInOut(t / 2);
	public static function smoothStepOut(t:Float):Float return 2 * smoothStepInOut(t / 2 + 0.5) - 1;
	public static function smoothStepInOut(t:Float):Float return t * t * (t * -2 + 3);
	public static function smootherStepIn(t:Float):Float return 2 * smootherStepInOut(t / 2);
	public static function smootherStepOut(t:Float):Float return 2 * smootherStepInOut(t / 2 + 0.5) - 1;
	public static function smootherStepInOut(t:Float):Float return t * t * t * (t * (t * 6 - 15) + 10);
}
