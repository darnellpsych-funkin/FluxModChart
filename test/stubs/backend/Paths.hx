package backend;

class Paths
{
	/** carpeta donde están los data/<canción>/ de las pruebas */
	public static var root:String = 'test/data';
	public static function formatToSongPath(path:String):String
		return path.toLowerCase().split(' ').join('-');
	public static function getPath(file:String, ?type:Dynamic, ?parentfolder:String, ?modsAllowed:Bool = true):String
		return root + '/' + file;
}
