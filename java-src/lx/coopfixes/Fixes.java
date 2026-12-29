package lx.coopfixes;

import se.krka.kahlua.integration.annotations.LuaMethod;

/** Que arreglos estan encendidos. Todos arrancan asi; LXCF_Options.lua manda lo que elija el jugador. */
public final class Fixes {
    private Fixes() {}

    /** Vehiculo sin chunk: cerraba el juego al manejar. */
    public static volatile boolean vehicle = true;
    /** Apuntado y reticula de los jugadores 2 a 4. */
    public static volatile boolean aim = true;
    /** getPlayer() vuelve a ser el jugador 1 despues de actualizar a los demas. */
    public static volatile boolean firstPlayer = true;
    /** Contorno de blancos cuerpo a cuerpo de los jugadores 2 a 4. */
    public static volatile boolean outline = true;
    /** Mostrarlo aunque la opcion del juego este apagada (con Coop Melee Outline activo: es lo que hacia ese mod). */
    public static volatile boolean outlineAlways = false;
    /** Niebla del mapa por filas. */
    public static volatile boolean mapFog = true;
    /** Maniquíes sin volver a vestirse en cada redibujo y texturas de cadáveres que se liberan. */
    public static volatile boolean mannequins = true;
    public static volatile boolean tree = true;
    public static volatile boolean lunge = true;
    public static volatile boolean nullTexture = true;

    @LuaMethod(name = "lxcf_isLoaded", global = true)
    public static boolean isLoaded() { return true; }

    /** Devuelve false si no hay un arreglo con ese nombre. */
    @LuaMethod(name = "lxcf_set", global = true)
    public static boolean set(String name, boolean on) {
        switch (name == null ? "" : name) {
            case "vehicle": vehicle = on; return true;
            case "aim": aim = on; return true;
            case "firstPlayer": firstPlayer = on; return true;
            case "outline": outline = on; return true;
            case "outlineAlways": outlineAlways = on; return true;
            case "mapFog": mapFog = on; return true;
            case "mannequins": mannequins = on; return true;
            case "tree": tree = on; return true;
            case "lunge": lunge = on; return true;
            case "nullTexture": nullTexture = on; return true;
            default: return false;
        }
    }
}
