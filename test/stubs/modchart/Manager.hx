package modchart;

import modchart.engine.PlayField;

class Manager
{
	public static var instance:Manager;
	public var playfields:Array<PlayField> = [];
	public function new()
	{
		instance = this;
		addPlayfield();
	}
	public inline function addPlayfield()
		playfields.push(new PlayField());
}
