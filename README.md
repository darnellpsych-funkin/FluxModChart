# FluxModChart

Add-on de modcharts para **[Flux Engine](https://github.com/darnellpsych-funkin/FNF-FluxEngine)** encima de **[FunkinModchart](https://github.com/TheoDevelops/FunkinModchart)**.

La versión 1.0 agrega la **compatibilidad con Modcharting Tools** (el de [TheZoroForce240](https://github.com/TheZoroForce240/FNF-Modcharting-Tools) y sus forks): los mods de Psych que traen un `modchart.json` o que usan `startMod`, `ease`, `set`... funcionan sin cambiar nada.

| Engine | Estado |
|---|---|
| [Flux Engine](https://github.com/darnellpsych-funkin/FNF-FluxEngine) | Viene incluido |
| Psych Engine 0.7 / 1.0 (con FunkinModchart) | Se puede agregar (ver [Agregarlo a un engine](#agregarlo-a-un-engine)) |

## Cómo funciona

Modcharting Tools calcula dónde va cada flecha y cada nota (posición, ángulo, escala, transparencia, z) y las dibuja con su propio `PlayfieldRenderer`. FluxModChart hace **las mismas cuentas** (el código de los modificadores es el de Modcharting Tools) y se las pasa a FunkinModchart, que dibuja todo:

- Un modificador de FunkinModchart (`fluxmodchart.FluxMTBridge`) va justo después de `reverse` en cada PlayField y pone cada flecha, nota y splash donde la pondría Modcharting Tools.
- FunkinModchart hace la perspectiva igual que Modcharting Tools (FOV de 90°, `z * 0.001` desde el centro de la pantalla), así que la posición, el tamaño y el orden por `z` quedan iguales.
- Cada playfield de Modcharting Tools es un PlayField de FunkinModchart. Las notas largas siguen el mismo camino (con las notas largas curvas de FunkinModchart).
- Los modificadores de FunkinModchart (`startModchart`, `setPercent`...) se pueden usar al mismo tiempo: se suman después.

## Modcharts de Modcharting Tools

### `modchart.json`

En `data/<canción>/` de la canción (en el mod o en assets). Primero se busca `modchart-<dificultad>.json` (como en el fork de EdwhakKB) y después `modchart.json`. Se carga solo al empezar la canción:

```json
{
	"playfields": 2,
	"modifiers": [
		["drunk", "DrunkXModifier", "", -1],
		["tipsyLane", "TipsyXModifier", "lane", -1, 5],
		["zPF1", "ZModifier", "", 1]
	],
	"events": [
		["set", [0, "1, drunk"]],
		["ease", [16, 4, "cubeInOut", "-300, zPF1, 2, drunk:speed"]],
		["set", [32, "1, tipsyLane"], [true, 3, 4]]
	]
}
```

- `modifiers`: `[nombre, clase, tipo, playfield, carril]`. El tipo es `""` (todos), `"player"`, `"opponent"` o `"lane"` (con el carril, de `0` a `7` en 4K: primero los del oponente). El playfield `-1` es en todos.
- `events`: `["set", [beat, "valor, modificador, ..."]]` y `["ease", [beat, duración en beats, ease, "valor, modificador, ..."]]`. `modificador:sub` cambia un submodificador (`drunk:speed`). El tercer valor `[true, veces, beats]` repite el evento.
- `"mtVersion"` (de FluxModChart, opcional): `"original"`, `"edwhak"` o `"glow"` (ver [Versiones](#versiones)).
- `customMods/<Nombre>.hx` al lado del json: modificadores hechos en HScript (con el HScript de Psych). El script define `initMod(mod)` y ahí cambia `mod.noteMath`, `mod.strumMath`, `mod.incomingAngleMath`, `mod.curPosMath` o `mod.noteDistMath`. En el json se usan con su nombre como clase.

### Funciones de Lua

| Función | Qué hace |
|---|---|
| `startMod(nombre, clase, tipo, playfield)` | Crea un modificador (la clase puede ir sin `Modifier`: `'Drunk'`) |
| `setMod(nombre, valor)` | Cambia el valor ya |
| `setSubMod(nombre, sub, valor)` | Cambia un submodificador ya (`speed`, `x`, `y`...) |
| `setModTargetLane(nombre, carril)` | El carril de un modificador de tipo `lane` |
| `setModPlayfield(nombre, playfield)` | En qué playfield está |
| `addPlayfield(x, y, z)` | Otra copia de las flechas, movida (devuelve su número) |
| `removePlayfield(número)` | Saca un playfield |
| `set(beat, 'valor, nombre, ...')` | Cambia valores en un beat |
| `ease(beat, beats, ease, 'valor, nombre, ...', tag)` | Los lleva a esos valores en un beat, durante unos beats |
| `tweenModifier(nombre, valor, segundos, ease, tag)` | Tween desde ahora |
| `tweenModifierSubValue(nombre, sub, valor, segundos, ease, tag)` | Tween de un submodificador |
| `setModEaseFunc(nombre, ease)` | El ease de los `EaseCurve` |
| `getMod(nombre)` / `getSubMod(nombre, sub)` | El valor actual (de FluxModChart) |
| `setModchartingToolsVersion(versión)` | `'original'`, `'edwhak'` o `'glow'` (de FluxModChart) |

Cuando termina un tween se llama `onModifierComplete(tag)` en los scripts (como en el fork de EdwhakKB). `addPlayfield()` sin `x, y, z` en una canción que no usa Modcharting Tools sigue siendo el de FunkinModchart.

Los textos de `set` y `ease` pueden tener espacios y saltos de línea:

```lua
function onCreatePost()
	startMod('reverse', 'ReverseModifier', '', -1)
	startMod('drunk', 'DrunkXModifier', '', -1)
	ease(16, 2, 'expoOut', [[
		1, reverse,
		1.5, drunk,
		4, drunk:speed
	]])
end
```

### HScript y los otros lenguajes

Las mismas funciones, con `set` y `ease` llamados **`setModValue`** y **`easeModValue`** (como en el fork de EdwhakKB). También están las clases (`PlayfieldRenderer`, `Modifier`, `ModifierSubValue`, `NotePositionData`, `NoteMovement`, `ModchartUtil`...) y `game.playfieldRenderer`, como en Modcharting Tools:

```haxe
startMod('custom', 'Modifier', '', -1);
var mod = game.playfieldRenderer.modifiers.get('custom');
mod.noteMath = function(noteData, lane, curPos, pf) {
	noteData.z += mod.currentValue * -500;
};
easeModValue(32, 4, 'cubeInOut', '1, custom');
```

### Versiones

Los forks de Modcharting Tools cambiaron las cuentas de algunos modificadores. Todas las clases de los tres funcionan; las que cambian se calculan según la versión elegida:

| Versión | De dónde | Qué cambia |
|---|---|---|
| `edwhak` (la de siempre) | [Fork de EdwhakKB](https://github.com/EdwhakKB/FNF-Modcharting-Tools), el de Psych 0.7 | — |
| `original` | [Modcharting Tools 1.0.1](https://github.com/TheZoroForce240/FNF-Modcharting-Tools) | `TipsyX/Y/Z`, `Mini` y `BounceY` como en Psych 0.6.3 |
| `glow` | [Fork de Glowsoony](https://github.com/Glowsoony/FNF-Modcharting-Tools) | `Reverse` (y `Split`, `Cross`, `Alternate`) refleja desde el centro, `Stealth`, `Sudden`, `Hidden`, `Vanish` y `Blink` con brillo, `EaseCurveScale` multiplica, `ArrowPath` con varias rutas, y las notas van a 0.55 |

Se elige con `setModchartingToolsVersion` o con `"mtVersion"` en el json, y cada canción empieza con `edwhak`.

### Modificadores

Más de 240: los de Modcharting Tools (`Drunk`, `Tipsy`, `Reverse`, `IncomingAngle`, `Rotate`, `StrumLineRotate`, `Bumpy`, `X/Y/Z`, `Confusion`, `Scale`, `Speed`, `Stealth`, `Invert`, `Flip`, `Mini`, `Shrink`, `Beat`, `Bounce`, `EaseCurve`, `InvertSine`, `Boost`, `Brake`, `Jump`), los del fork de EdwhakKB (`Split`, `Cross`, `Alternate`, `Wave`, `TimeStop`, `Sudden`, `Hidden`, `Vanish`, `Skew`, `Dizzy`, `TanDrunk`, `TanWave`, `Twirl`, `Roll`, `Cosecant`, `ShakyNotes`, `Tordnado`, `ZigZag`, `ArrowPath`...) y los del fork de Glowsoony (`Tornado`, `SawTooth`, `Square`, `Attenuate`, `Paralysis`, `Center`, `StrumBounce`, `StrumCircle` y las versiones `Angle`, `Scale` y `Skew` de casi todos).

### Diferencias con Modcharting Tools

- Las notas largas las dibuja FunkinModchart (curvas, siguiendo el mismo camino).
- Se respeta la transparencia de las flechas que pone el juego (la entrada al empezar la canción, las del oponente en middlescroll).
- Los tweens siguen la velocidad de la canción (Gameplay Changers).
- No tiene el editor de modcharts de Modcharting Tools, y cambiar `ModchartUtil.defaultFOV` no cambia la perspectiva.

## Agregarlo a un engine

En Psych Engine 0.7 / 1.0 con FunkinModchart (en Flux Engine ya está):

1. Agregar `src` como classpath (o `haxelib git fluxmodchart https://github.com/darnellpsych-funkin/FluxModChart`).
2. En `PlayState`:
   ```haxe
   public var playfieldRenderer(get, never):modcharting.PlayfieldRenderer;
   function get_playfieldRenderer() return modcharting.PlayfieldRenderer.get();
   ```
   y en `startCountdown()`, después de `generateStaticArrows(1)`: `fluxmodchart.FluxModChart.onStrumsCreated(this);`
3. Las funciones: `modcharting.ModchartFuncs.loadLuaFunctions(this)` en el constructor de `FunkinLua` y `modcharting.ModchartFuncs.loadHScriptFunctions(this)` en el `preset()` de `HScript`.

## Pruebas

Sin Flixel (con `test/stubs`): `haxe test/test.hxml`, o compiladas a C++ con `haxe test/test-cpp.hxml`. Con `FLUXMODCHART_SONG=<carpeta con un modchart.json>` además juega esa canción entera.

## Créditos y licencias

- **FluxModChart**: joaquinalonso. El código de `src/fluxmodchart` y las pruebas tienen licencia [EPL 2.0](LICENSE).
- **Modcharting Tools**: [TheZoroForce240](https://github.com/TheZoroForce240/FNF-Modcharting-Tools), con UncertainProd, [EdwhakKB](https://github.com/EdwhakKB/FNF-Modcharting-Tools), Vortex2Oblivion, [Glowsoony](https://github.com/Glowsoony/FNF-Modcharting-Tools) y colaboradores. El código de `src/modcharting` sale de ahí y sigue con licencia [Apache 2.0](LICENSE-Apache-2.0.txt) (ver [NOTICE.md](NOTICE.md)).
- **FunkinModchart**: [TheoDev](https://github.com/TheoDevelops/FunkinModchart), licencia Apache 2.0 (no viene en este repositorio).
