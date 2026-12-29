package lx.coopfixes;

import java.lang.reflect.Field;

import zombie.characters.IsoPlayer;
import zombie.core.physics.BallisticsController;

/**
 * El "jugador actual" GLOBAL del juego (IsoPlayer.instance, lo que en Lua es getPlayer()).
 *
 * 1) BallisticsController.update() pasa la reticula a coordenadas del mundo con IsoUtils.XToIso(x, y, z),
 *    que usa la camara de ese jugador global y no la del duenio del arma. El juego lo corrige solo mientras
 *    actualiza a cada jugador, pero CombatManager.update() corre antes, con el jugador 1 puesto: para los
 *    demas el rayo salia de la camara del 1 y nunca encontraba al zombie. Se cambia solo durante ese metodo,
 *    que es Java puro: ningun mod llega a verlo. (Hasta la 1.4 se cambiaba durante toda la actualizacion del
 *    jugador, con sus eventos de Lua adentro.)
 *
 * 2) Al terminar de actualizar a los jugadores, el juego deja puesto al ultimo. Los mods que preguntan
 *    getPlayer() en OnTick recibian al 2 (o a un NPC que sea IsoPlayer). Se vuelve a poner al 1, que es lo
 *    que esos mods esperan y lo que el propio juego hace al empezar cada cuadro.
 */
public final class CurrentPlayer {
    private CurrentPlayer() {}

    private static final Field OWNER = owner();
    private static boolean announced = false;

    private static Field owner() {
        try {
            Field f = BallisticsController.class.getDeclaredField("isoGameCharacter");
            f.setAccessible(true);
            return f;
        } catch (Throwable t) {
            System.err.println("[LX_CoopFixes] apuntado de los jugadores 2-4: cambio el juego y no se puede corregir: " + t);
            return null;
        }
    }

    /** Pone al duenio del arma. Devuelve a quien hay que volver, o null si no cambio nada. */
    public static IsoPlayer push(BallisticsController controller) {
        try {
            if (!Fixes.aim || OWNER == null || !(OWNER.get(controller) instanceof IsoPlayer p) || !p.isLocalPlayer()) return null;
            IsoPlayer prev = IsoPlayer.getInstance();
            if (prev == null || prev == p) return null;
            IsoPlayer.setInstance(p);
            if (!announced) {
                announced = true;
                System.out.println("[LX_CoopFixes] apuntado del jugador " + (p.getIndex() + 1) + " calculado con su propia camara");
            }
            return prev;
        } catch (Throwable t) {
            return null;
        }
    }

    public static void pop(IsoPlayer prev) {
        if (prev != null) IsoPlayer.setInstance(prev);
    }

    /** Despues de actualizar a un jugador que no es el 1. */
    public static void backToFirst(IsoPlayer updated) {
        IsoPlayer first = IsoPlayer.players[0];
        if (Fixes.firstPlayer && first != null && updated != first && IsoPlayer.getInstance() == updated) IsoPlayer.setInstance(first);
    }
}
