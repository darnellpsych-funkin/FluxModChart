package;

import backend.ClientPrefs;
import backend.Conductor;
import backend.Difficulty;
import backend.Paths;
import fluxmodchart.FluxModChart;
import fluxmodchart.FluxMTBridge;
import modchart.Manager;
import modchart.backend.math.Vector3;
import modcharting.ModchartFuncs;
import modcharting.ModchartUtil;
import modcharting.NoteMovement;
import modcharting.NotePositionData;
import modcharting.PlayfieldRenderer;
import openfl.geom.Vector3D;
import states.PlayState;

/**
 * Pruebas de la compatibilidad con Modcharting Tools (sin Flixel: test/stubs).
 *   haxe test/test.hxml
 *   FLUXMODCHART_SONG=<carpeta con un modchart.json> haxe test/test.hxml   (además prueba esa canción entera)
 */
class TestMT
{
	static var checks = 0;
	static var fails = 0;

	static function check(name:String, ok:Bool, ?info:String)
	{
		checks++;
		if (!ok)
		{
			fails++;
			Sys.println('FALLA: $name' + (info != null ? ' ($info)' : ''));
		}
	}

	static function near(name:String, got:Float, want:Float, eps:Float = 1e-6)
		check(name, Math.abs(got - want) <= eps, 'dio $got, se esperaba $want');

	static function newSong(?downScroll:Bool = false, ?speed:Float = 1, ?bpm:Float = 120, ?song:String = 'sin-modchart'):PlayState
	{
		if (PlayfieldRenderer.current != null)
			PlayfieldRenderer.current.destroy();
		Manager.instance = null;
		FluxModChart.setMTVersion('edwhak');
		ClientPrefs.data.downScroll = downScroll;
		PlayState.SONG = {song: song, speed: speed, bpm: bpm};
		Conductor.bpm = bpm;
		Conductor.songPosition = 0;
		Conductor.bpmChangeMap = [];
		var game = new PlayState();
		game.songSpeed = speed;
		game.makeStrums(4, downScroll);
		FluxModChart.onStrumsCreated(game);
		return game;
	}

	/** startMod como lo llama Lua (rearma la tabla de modificadores). */
	static function startMod(name:String, modClass:String, type:String = '', pf:Int = -1)
	{
		ModchartFuncs.startMod(name, modClass, type, pf);
		PlayfieldRenderer.get().modifierTable.reconstructTable();
	}

	/** Avanza la canción frame por frame (60 fps) hasta time milisegundos. */
	static function playUntil(time:Float)
	{
		var r = PlayfieldRenderer.current;
		while (Conductor.songPosition < time)
		{
			var dt = Math.min(1000 / 60, time - Conductor.songPosition);
			Conductor.songPosition += dt;
			if (r != null)
				r.update(dt / 1000);
		}
	}

	/** Lo que dibuja FunkinModchart (stub con su perspectiva) para una flecha o nota. */
	static function draw(field:Int, lane:Int, player:Int, ?distance:Null<Float>)
	{
		var group = Manager.instance.playfields[field].modifiers;
		var isTap = distance != null;
		return group.getPath(new Vector3(), Conductor.songPosition, isTap ? Conductor.songPosition + distance : 0, isTap ? distance : 0, lane, player, isTap);
	}

	/** Lo que dibujaría el PlayfieldRenderer de Modcharting Tools (centro de la flecha después de la perspectiva). */
	static function mtDraw(d:NotePositionData):{x:Float, y:Float, scale:Float}
	{
		var w = NoteMovement.strumWidths[d.lane], h = NoteMovement.strumHeights[d.lane];
		var p = ModchartUtil.calculatePerspective(new Vector3D(d.x + w / 2, d.y + h / 2, d.z * 0.001), ModchartUtil.defaultFOV * (Math.PI / 180), -(w / 2), -(h / 2));
		return {x: p.x + w / 2, y: p.y + h / 2, scale: 1 / -p.z};
	}

	static function main()
	{
		Paths.root = 'test/data';
		testSinModchart();
		testDefaults();
		testReverseYDownscroll();
		testPerspectiva();
		testVersiones();
		testEventos();
		testPlayfields();
		testCustom();
		testJson();
		testTodos();
		var song = Sys.getEnv('FLUXMODCHART_SONG');
		if (song != null && song.length > 0)
			testCancion(song);
		Sys.println('$checks pruebas, $fails fallas');
		Sys.exit(fails > 0 ? 1 : 0);
	}

	static function testSinModchart()
	{
		newSong();
		check('sin modchart.json no se crea nada', PlayfieldRenderer.current == null && Manager.instance == null);
		// addPlayfield sin x, y, z es el de FunkinModchart
		var index = ModchartFuncs.addPlayfieldAuto(null, null, null);
		check('addPlayfield() de FunkinModchart', index == 1 && Manager.instance.playfields.length == 2 && !PlayfieldRenderer.isUsed());
	}

	static function testDefaults()
	{
		var game = newSong();
		startMod('drunk', 'DrunkXModifier', '', -1);
		var r = PlayfieldRenderer.current;
		check('startMod enciende el modchart', r != null && r.used && r.drawing && Manager.instance != null);
		check('el Manager va arriba de las notas', game.members.indexOf(Manager.instance) == game.members.indexOf(game.noteGroup) + 1);
		var ids = Manager.instance.playfields[0].modifiers.ids();
		check('el puente va después de reverse', ids.join(',') == 'reverse,${FluxMTBridge.NAME},confusion,stealth,skew,zoom', ids.join(','));
		check('modificadores por carril', r.modifiers.exists('x0') && r.modifiers.exists('confusion7') && !r.modifiers.exists('x8'));

		var s = r.getStrumData(new NotePositionData(), 0, 0);
		near('flecha 0 x', s.x, 92);
		near('flecha 0 y', s.y, 50);
		var n = r.getNoteData(new NotePositionData(), 5, 0, 1000, 1000);
		near('nota a 1000 ms (velocidad 1)', n.y, 50 + 1000 * 0.45);
		near('nota x', n.x, 92 + 112 + 640);

		var out = draw(0, 0, 0);
		near('FunkinModchart dibuja la flecha en su centro (x)', out.pos.x, 92 + 55);
		near('FunkinModchart dibuja la flecha en su centro (y)', out.pos.y, 50 + 56);
		var out2 = draw(0, 1, 1, 500);
		near('nota del jugador (x)', out2.pos.x, 92 + 112 + 640 + 55);
		near('nota del jugador (y)', out2.pos.y, 50 + 500 * 0.45 + 56);
	}

	static function testReverseYDownscroll()
	{
		newSong();
		startMod('reverse', 'ReverseModifier', '', -1);
		ModchartFuncs.setMod('reverse', 1);
		var r = PlayfieldRenderer.current;
		near('reverse: la flecha baja 520', r.getStrumData(new NotePositionData(), 2, 0).y, 570);
		near('reverse: las notas vienen de arriba', r.getNoteData(new NotePositionData(), 2, 0, 1000, 1000).y, 570 - 450);

		newSong(true, 2);
		var r = PlayfieldRenderer.get();
		r.use();
		near('downscroll: flecha abajo', r.getStrumData(new NotePositionData(), 0, 0).y, 570);
		near('downscroll: nota arriba (velocidad 2)', r.getNoteData(new NotePositionData(), 0, 0, 500, 500).y, 570 - 500 * 2 * 0.45);
	}

	static function testPerspectiva()
	{
		newSong();
		ModchartFuncs.setMod('z', 300);
		startMod('confusion', 'ConfusionModifier', '', -1);
		ModchartFuncs.setMod('confusion', 45);
		var r = PlayfieldRenderer.current;
		for (lane in [0, 3, 6])
		{
			var player = lane >= 4 ? 1 : 0;
			var d = r.getStrumData(new NotePositionData(), lane, 0);
			var mt = mtDraw(d);
			var out = draw(0, lane % 4, player);
			near('z=300 x igual que Modcharting Tools ($lane)', out.pos.x, mt.x, 1e-6);
			near('z=300 y igual que Modcharting Tools ($lane)', out.pos.y, mt.y, 1e-6);
			near('z=300 tamaño igual que Modcharting Tools ($lane)', 1 / out.pos.z, mt.scale, 1e-9);
			near('confusion pasa como ángulo', out.visuals.angleZ, 45);
		}
		var d = r.getNoteData(new NotePositionData(), 1, 0, 800, 800);
		var mt = mtDraw(d);
		var out = draw(0, 1, 0, 800);
		near('nota con z (x)', out.pos.x, mt.x, 1e-6);
		near('nota con z (y)', out.pos.y, mt.y, 1e-6);

		startMod('mini', 'MiniModifier', '', -1);
		ModchartFuncs.setMod('mini', 0.5);
		var out = draw(0, 1, 0);
		near('mini: la mitad de la escala', out.visuals.scaleX, 0.5, 1e-9);
	}

	static function testVersiones()
	{
		newSong();
		Conductor.songPosition = 1000;
		startMod('tipsy', 'TipsyXModifier', '', -1);
		ModchartFuncs.setMod('tipsy', 1);
		var r = PlayfieldRenderer.current;
		var ed = r.getStrumData(new NotePositionData(), 1, 0).x - 92 - 112;
		near('tipsy de EdwhakKB', ed, Math.cos(0) * 0 + flixel.math.FlxMath.fastCos((1000 * 0.001 * 1.2 + 1 * 2.0) * 5 * 1 * 0.2) * 112 * 0.4, 1e-9);

		newSong();
		Conductor.songPosition = 1000;
		check('versión original', FluxModChart.setMTVersion('zoro') == 'original');
		startMod('tipsy', 'TipsyXModifier', '', -1);
		ModchartFuncs.setMod('tipsy', 1);
		var r = PlayfieldRenderer.current;
		check('original usa su propia clase', Type.getClassName(Type.getClass(r.modifiers.get('tipsy'))) == 'modcharting.variants.original.TipsyXModifier');
		var og = r.getStrumData(new NotePositionData(), 1, 0).x - 92 - 112;
		near('tipsy de Modcharting Tools 1.0.1', og, flixel.math.FlxMath.fastCos(1000 * 0.001 * 1.2 + 1 * 2.0 + 1 * 0.2) * 112 * 0.4, 1e-9);

		newSong();
		FluxModChart.setMTVersion('glow');
		startMod('reverse', 'Reverse', '', -1);
		ModchartFuncs.setMod('reverse', 1);
		var r = PlayfieldRenderer.current;
		var center = 720 / 2 - 112 / 2;
		near('reverse de Glowsoony refleja desde el centro', r.getStrumData(new NotePositionData(), 0, 0).y, 50 - 2 * (50 - center));
		near('glow usa 0.55', r.getNoteData(new NotePositionData(), 0, 0, 1000, 1000).y, 50 + 550 - 2 * (50 + 550 - center));
		check('versión que no existe', FluxModChart.setMTVersion('nada') == 'glow');
		r.destroy();
		check('cada canción empieza con edwhak', FluxModChart.mtVersion == 'edwhak');
	}

	static function testEventos()
	{
		var game = newSong(false, 1, 120);
		startMod('drunk', 'DrunkXModifier', '', -1);
		startMod('tipsy', 'TipsyYModifier', '', -1);
		ModchartFuncs.set(2, '1, drunk, 3, drunk:speed');
		ModchartFuncs.ease(4, 2, 'linear', '
			1, tipsy,
			4, tipsy:speed
		');
		var r = PlayfieldRenderer.current;
		playUntil(990);
		near('set todavía no', r.modifiers.get('drunk').currentValue, 0);
		playUntil(1000);
		near('set en el beat 2', r.modifiers.get('drunk').currentValue, 1);
		near('set de un submodificador', r.modifiers.get('drunk').subValues.get('speed').value, 3);
		playUntil(2500);
		near('ease a la mitad', r.modifiers.get('tipsy').currentValue, 0.5, 0.03);
		near('ease del submodificador a la mitad', r.modifiers.get('tipsy').subValues.get('speed').value, 2.5, 0.1);
		playUntil(3100);
		near('ease terminado', r.modifiers.get('tipsy').currentValue, 1);
		near('submodificador terminado', r.modifiers.get('tipsy').subValues.get('speed').value, 4);

		// un evento que llega tarde salta a donde tendría que estar
		ModchartFuncs.ease(5, 4, 'linear', '0, tipsy');
		r.update(0);
		near('ease tarde', r.modifiers.get('tipsy').currentValue, 1 - (3100 - 2500) / 2000, 0.001);
		// y uno que ya terminó queda en su valor final
		ModchartFuncs.ease(0, 1, 'cubeInOut', '7, drunk');
		r.update(0);
		near('ease que ya terminó', r.modifiers.get('drunk').currentValue, 7);

		// tweenModifier en segundos, con tag y onModifierComplete
		ModchartFuncs.tweenModifier('drunk', 2, 0.5, 'quadOut', null, 'miTween');
		playUntil(3700);
		near('tweenModifier terminado', r.modifiers.get('drunk').currentValue, 2);
		check('onModifierComplete', game.calls.indexOf('onModifierComplete [miTween]') >= 0, game.calls.join(' | '));

		// cambios de BPM: el beat 4 a 120 y después a 60
		newSong(false, 1, 120);
		Conductor.bpmChangeMap = [{stepTime: 0, songTime: 0, bpm: 120}, {stepTime: 8, songTime: 1000, bpm: 60}];
		near('getTimeFromBeat con cambio de BPM', ModchartUtil.getTimeFromBeat(4), 1000 + 2 * 1000);
	}

	static function testPlayfields()
	{
		newSong();
		startMod('drunkPF0', 'DrunkXModifier', '', 0);
		var index = ModchartFuncs.addPlayfieldAuto(0, 0, 0);
		var r = PlayfieldRenderer.current;
		check('addPlayfield de Modcharting Tools', index == 1 && r.playfields.length == 2 && Manager.instance.playfields.length == 2);
		startMod('zPF1', 'ZModifier', '', 1);
		ModchartFuncs.setMod('zPF1', -300);
		check('cada PlayField tiene su puente', Manager.instance.playfields[1].modifiers.ids()[1] == FluxMTBridge.NAME);
		near('el modificador del playfield 1 solo mueve ese', r.getStrumData(new NotePositionData(), 0, 1).z, -300);
		near('el playfield 0 no se mueve', r.getStrumData(new NotePositionData(), 0, 0).z, 0);
		ModchartFuncs.addPlayfield(100, -20, 0);
		near('offset de un playfield', r.getStrumData(new NotePositionData(), 0, 2).x, 192);
		var removed = Manager.instance.playfields[1];
		ModchartFuncs.removePlayfield(1);
		check('removePlayfield saca su PlayField', Manager.instance.playfields.length == 2 && !Manager.instance.playfields.contains(removed) && removed.destroyed);
		near('el que era el 2 ahora es el 1', r.getStrumData(new NotePositionData(), 0, 1).x, 192);
	}

	static function testCustom()
	{
		newSong();
		startMod('custom', 'Modifier', '', -1);
		var r = PlayfieldRenderer.current;
		var mod = r.modifiers.get('custom');
		mod.noteMath = function(data:NotePositionData, lane:Int, curPos:Float, pf:Int) data.z += mod.currentValue * -500;
		mod.incomingAngleMath = function(lane:Int, curPos:Float, pf:Int) return [0.0, 90.0];
		ModchartFuncs.setMod('custom', 1);
		var n = r.getNoteData(new NotePositionData(), 0, 0, 1000, 1000);
		near('modificador hecho en el script (z)', n.z, -500);
		near('ángulo de entrada de 90: la nota viene de un costado', n.y, 50, 1e-6);
		check('ángulo de entrada de 90: x', Math.abs(n.x - 92) > 400, '${n.x}');
	}

	static function testJson()
	{
		var game = newSong(false, 1, 120, 'con-modchart');
		var r = PlayfieldRenderer.current;
		check('modchart.json se carga solo', r != null && r.used && r.modchart.loaded, r == null ? 'sin renderer' : r.modchart.path);
		check('mtVersion del json', FluxModChart.mtVersion == 'original');
		check('playfields del json', r.playfields.length == 2 && Manager.instance.playfields.length == 2);
		check('modificadores del json', r.modifiers.exists('drunk') && r.modifiers.exists('tipsyLane') && r.modifiers.get('tipsyLane').targetLane == 5);
		check('clase original por mtVersion', Type.getClassName(Type.getClass(r.modifiers.get('mini'))) == 'modcharting.variants.original.MiniModifier');
		playUntil(500);
		near('set del json', r.modifiers.get('drunk').currentValue, 0.5);
		playUntil(1499);
		near('repetición: todavía no', r.modifiers.get('stealth').currentValue, 0);
		playUntil(1500);
		near('repetición 0', r.modifiers.get('stealth').currentValue, 1);
		playUntil(2000);
		near('repetición 1', r.modifiers.get('stealth').currentValue, 0);
		playUntil(3500);
		near('repetición 2 (hasta el count)', r.modifiers.get('stealth').currentValue, 1);
		playUntil(5500);
		near('no hay repetición 3', r.modifiers.get('stealth').currentValue, 0);

		Difficulty.current = 'Hard';
		newSong(false, 1, 120, 'con-dificultad');
		check('modchart-hard.json antes que modchart.json', PlayfieldRenderer.current.modifiers.exists('soloHard') && PlayfieldRenderer.current.modchart.hasDifficultyModchart);
		Difficulty.current = 'Easy';
		newSong(false, 1, 120, 'con-dificultad');
		check('sin modchart-easy.json usa modchart.json', PlayfieldRenderer.current.modifiers.exists('normal') && !PlayfieldRenderer.current.modifiers.exists('soloHard'));
		Difficulty.current = 'Hard';
	}

	/** Todos los modificadores de todos los módulos, con valores raros, no tienen que romper nada. */
	static function classNames(file:String):Array<String>
	{
		var names:Array<String> = [];
		var re = ~/^\s*class\s+(\w+)\s+extends/m;
		var text = ~/\/\*[\s\S]*?\*\//g.replace(sys.io.File.getContent(file), ''); // sin las clases comentadas
		while (re.match(text))
		{
			names.push(re.matched(1));
			text = re.matchedRight();
		}
		return names;
	}

	static function testTodos()
	{
		var base = classNames('src/modcharting/Modifier.hx').concat(classNames('src/modcharting/ModifiersGlow.hx'));
		var variants = ['edwhak' => [], 'original' => classNames('src/modcharting/variants/original/Modifiers.hx'), 'glow' => classNames('src/modcharting/variants/glow/Modifiers.hx')];
		check('se encontraron los modificadores', base.length > 240, '${base.length}');
		var bad:Array<String> = [];
		for (version in ['edwhak', 'original', 'glow'])
		{
			newSong();
			FluxModChart.setMTVersion(version);
			Conductor.songPosition = 12345;
			var r = PlayfieldRenderer.get();
			var names = base.concat(variants.get(version));
			for (name in names)
			{
				if (variants.get(version).contains(name) && !StringTools.startsWith(Type.getClassName(ModchartFuncs.resolveModifierClass(name)), 'modcharting.variants.' + version))
					bad.push('$version: $name no usa su variante');
				if (ModchartFuncs.resolveModifierClass(name) == null)
				{
					bad.push('$name no se encuentra');
					continue;
				}
				startMod('m_' + name, name, '', -1);
				var mod = r.modifiers.get('m_' + name);
				mod.currentValue = mod.baseValue + 0.37;
				for (sub in mod.subValues)
					sub.value = sub.value + 0.21;
			}
			r.modifierTable.reconstructTable();
			for (mod in r.modifiers)
				if (mod.doesUpdate()) mod.update(1 / 60);
			for (lane in 0...8)
			{
				for (dist in [-200.0, 0.0, 300.0, 2500.0])
				{
					var d = dist == 0 ? r.getStrumData(new NotePositionData(), lane, 0) : r.getNoteData(new NotePositionData(), lane, 0, Conductor.songPosition + dist, dist);
					for (v in [d.x, d.y, d.z, d.angle, d.alpha, d.scaleX, d.scaleY, d.skewX, d.skewY])
						if (Math.isNaN(v))
						{
							bad.push('$version: NaN en el carril $lane a $dist ms');
							break;
						}
				}
			}
		}
		check('todos los modificadores juntos', bad.length == 0, bad.slice(0, 8).join('; '));
	}

	/** Una canción entera de Modcharting Tools (por ejemplo la carpeta fusion-reactor de sus ejemplos). */
	static function testCancion(folder:String)
	{
		var tmp = '/tmp/fluxmodchart_cancion';
		var song = 'cancion';
		sys.FileSystem.createDirectory('$tmp/data/$song');
		sys.io.File.copy('$folder/modchart.json', '$tmp/data/$song/modchart.json');
		var oldRoot = Paths.root;
		Paths.root = tmp;
		var game = newSong(false, 2.8, 150, song);
		var r = PlayfieldRenderer.current;
		Sys.println('canción de prueba: ${Lambda.count(r.modifiers)} modificadores, ${r.playfields.length} playfields, ${r.eventManager.length} eventos');
		check('la canción tiene su modchart', r.used && Manager.instance.playfields.length == r.playfields.length);
		var frames = 0, drawn = 0, infinite = 0, nan = 0;
		var start = haxe.Timer.stamp();
		while (r.eventManager.length > 0 || frames < 60)
		{
			Conductor.songPosition += 1000 / 60;
			r.update(1 / 60);
			frames++;
			if (frames % 6 != 0) continue;
			for (field in 0...Manager.instance.playfields.length)
				for (lane in 0...8)
					for (dist in [-100.0, 0.0, 400.0, 1500.0])
					{
						var out = dist == 0 ? draw(field, lane % 4, lane >= 4 ? 1 : 0) : draw(field, lane % 4, lane >= 4 ? 1 : 0, dist);
						drawn++;
						if (Math.isNaN(out.pos.x) || Math.isNaN(out.pos.y)) nan++;
						else if (!Math.isFinite(out.pos.x) || !Math.isFinite(out.pos.y)) infinite++;
					}
			if (frames > 60 * 60 * 15) break;
		}
		Sys.println('  $frames frames ($drawn posiciones) en ${Math.round((haxe.Timer.stamp() - start) * 1000)} ms; NaN: $nan, infinitas (z > 1000): $infinite');
		check('la canción no da NaN', nan == 0);
		Paths.root = oldRoot;
	}
}
