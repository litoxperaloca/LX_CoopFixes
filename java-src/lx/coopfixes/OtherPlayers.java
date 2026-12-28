package lx.coopfixes;

import zombie.CombatManager;
import zombie.characters.IsoGameCharacter;
import zombie.characters.IsoPlayer;
import zombie.core.Core;
import zombie.core.textures.ColorInfo;
import zombie.inventory.types.HandWeapon;
import zombie.network.fields.hit.HitInfo;

/**
 * CombatManager.update() hace esto solo para IsoPlayer.players[0]:
 *
 *   updateReticle     blancos del arma de fuego. Sin eso, para el jugador 2 el circulo nunca se pone verde, no se
 *                     actualiza el % de acierto y nunca entra en RANGED_PRECISE_TARGET_FOUND, que es el modo que
 *                     "pega" la reticula al zombie.
 *   highlightTargets  contorno de los blancos cuerpo a cuerpo.
 *
 * Aca va lo mismo para los jugadores 2 a 4. Las dos son baratas si el jugador no esta apuntando.
 */
public final class OtherPlayers {
    private OtherPlayers() {}

    private static int errors = 0;
    private static boolean disabled = false;

    public static void update(CombatManager cm) {
        if (disabled || cm == null || !Fixes.aim && !Fixes.outline) return;
        for (int i = 1, n = Math.min(IsoPlayer.numPlayers, 4); i < n; ++i) {
            IsoPlayer p = IsoPlayer.players[i];
            try {
                if (p == null || p.isDead() || !p.isLocalPlayer() || !p.isWeaponReady()) continue;
                if (Fixes.aim) cm.updateReticle(p);
                if (Fixes.outline) outline(cm, p);
            } catch (Throwable t) {
                if (++errors <= 3) System.err.println("[LX_CoopFixes] blancos del jugador " + (i + 1) + ": " + t);
                if (errors >= 30) {
                    disabled = true;
                    System.err.println("[LX_CoopFixes] reticula y contorno de los jugadores 2-4 apagados por errores (el juego sigue normal)");
                }
            }
        }
    }

    /** CombatManager.highlightTargets, que es privado, en la mitad de ese jugador y con el color del juego. */
    static void outline(CombatManager cm, IsoPlayer p) {
        if (!p.isAiming() || p.isNpc() || !(Fixes.outlineAlways || Core.getInstance().getOptionMeleeOutline())) return;
        if (p.getPrimaryHandItem() instanceof HandWeapon weapon && weapon.isRanged()) return;
        cm.calculateAttackVars(p);
        cm.calculateHitInfoList(p);
        ColorInfo color = Core.getInstance().getBadHighlitedColor();
        int index = p.getIndex();
        for (HitInfo hit : p.getHitInfoList()) {
            if (hit.getObject() instanceof IsoGameCharacter target) {
                target.setOutlineHighlight(index, true);
                target.setOutlineHighlightCol(index, color.r, color.g, color.b, 1.0F);
            }
        }
    }
}
