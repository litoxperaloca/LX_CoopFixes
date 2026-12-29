package lx.coopfixes;

import java.lang.ref.WeakReference;
import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Map;
import java.util.Stack;
import java.util.WeakHashMap;
import zombie.core.Core;
import zombie.core.skinnedmodel.ModelManager;
import zombie.core.skinnedmodel.advancedanimation.AnimatedModel;
import zombie.core.skinnedmodel.model.ModelInstance;
import zombie.core.skinnedmodel.population.ClothingItem;
import zombie.core.skinnedmodel.visual.HumanVisual;
import zombie.core.skinnedmodel.visual.ItemVisual;
import zombie.core.skinnedmodel.visual.ItemVisuals;
import zombie.iso.fboRenderChunk.FBORenderCorpses;
import zombie.iso.objects.IsoMannequin;

/**
 * Tirones cerca de los maniquíes. El juego guarda cada pedazo de mapa ya dibujado y lo rehace cuando algo
 * cambia; caminando entre muebles eso pasa casi a cada paso, porque lo que te tapa se vuelve transparente.
 * Dos fallas del juego lo hacen caro donde hay maniquíes:
 *
 * 1. En cada rehecho los viste de cero: modelos nuevos y todas las texturas de cuerpo y ropa compuestas otra
 *    vez en la placa. Acá el trabajo de dibujo ya vestido se guarda y se vuelve a usar mientras el maniquí se
 *    vea igual: queda solo dibujarlo.
 * 2. En pantalla dividida los trabajos de dibujo (maniquíes y cadáveres) se encolan una vez por jugador en el
 *    mismo cuadro, y la segunda deja la cuenta de usos en más de cero para siempre: esas texturas no se liberan
 *    nunca. Un trabajo encolado ahora espera a terminar.
 *
 * Todo corre en el hilo principal. Ante cualquier error se apaga solo y sigue el juego original.
 */
public final class Mannequins {
    private Mannequins() {}

    /** Cuántos ya vestidos se guardan; el que hace más que no se dibuja deja el lugar. */
    static final int KEEP = 32;

    private static final class Owner {
        final WeakReference<IsoMannequin> mannequin;
        final long used;
        Owner(IsoMannequin mannequin, long used) { this.mannequin = new WeakReference<>(mannequin); this.used = used; }
    }

    /** Con qué aspecto quedó vestido cada modelo. */
    private static final Map<AnimatedModel, byte[]> DRESSED = new WeakHashMap<>();
    /** De qué maniquí es cada trabajo de dibujo terminado. */
    private static final Map<Object, Owner> OWNERS = new WeakHashMap<>();
    private static final ItemVisuals CLOTHES = new ItemVisuals();
    private static final ByteBuffer BUFFER = ByteBuffer.allocate(32768);

    private static Field pool, refCount, instance, player;
    private static Constructor<?> newJob;
    private static boolean broken = false;

    private static IsoMannequin current;
    private static Thread thread;
    private static byte[] looks;
    private static long clock = 0, started = 0;

    private static long reused = 0, dressings = 0, nanos = 0, nextReport = 100;

    private static void note(String msg) {
        System.out.println("[LX_CoopFixes] " + msg);
    }

    private static boolean on() {
        return Fixes.mannequins && !broken;
    }

    private static void fail(Throwable t) {
        broken = true;
        current = null;
        DRESSED.clear();
        OWNERS.clear();
        note("maniquies: arreglo apagado, sigue el juego original (" + t + ")");
    }

    private static Field open(Class<?> c, String name) throws Exception {
        Field f = c.getDeclaredField(name);
        f.setAccessible(true);
        return f;
    }

    private static void prepare() throws Exception {
        if (newJob != null) return;
        Class<?> job = Class.forName(FBORenderCorpses.class.getName() + "$RenderJob");
        pool = open(FBORenderCorpses.class, "jobPool");
        refCount = open(job, "renderRefCount");
        instance = open(AnimatedModel.class, "modelInstance");
        player = open(AnimatedModel.class, "animPlayer");
        Constructor<?> c = job.getDeclaredConstructor();
        c.setAccessible(true);
        newJob = c;
    }

    /** Empieza el dibujo de un maniquí: hasta end(), lo que se vista es él. */
    public static void begin(IsoMannequin mannequin) {
        current = on() ? mannequin : null;
        thread = Thread.currentThread();
        looks = null;
    }

    public static void end() {
        current = null;
    }

    /**
     * FBORenderCorpses.render(): el juego toma el último trabajo de la pila. Se deja ahí el que ya tiene vestido a
     * este maniquí, o uno sin dueño, para que un cadáver no le saque el suyo.
     */
    @SuppressWarnings("unchecked")
    public static void beforeJob(Object corpses, Object body) {
        IsoMannequin mannequin = body instanceof IsoMannequin ? (IsoMannequin) body : null;
        begin(mannequin);
        if (!on()) return;
        try {
            prepare();
            Stack<Object> jobs = (Stack<Object>) pool.get(corpses);
            int mine = -1, free = -1, oldest = -1, owned = 0;
            long oldestUse = Long.MAX_VALUE;
            for (int i = jobs.size() - 1; i >= 0 && mine < 0; i--) {
                Owner owner = OWNERS.get(jobs.get(i));
                IsoMannequin who = owner == null ? null : owner.mannequin.get();
                if (who == null) {
                    if (free < 0) free = i;
                } else if (who == mannequin) {
                    mine = i;
                } else {
                    owned++;
                    if (owner.used < oldestUse) { oldest = i; oldestUse = owner.used; }
                }
            }
            int pick = mine >= 0 ? mine : free;
            if (pick < 0 && mannequin != null && owned >= KEEP) pick = oldest;
            Object job = pick < 0 ? newJob.newInstance() : jobs.remove(pick);
            jobs.push(job);
            if (mannequin == null) OWNERS.remove(job);
            else OWNERS.put(job, new Owner(mannequin, ++clock));
        } catch (Throwable t) {
            fail(t);
        }
    }

    /**
     * AnimatedModel.setModelData(), que es lo caro.
     *
     * @return true = ya está vestido así, no hay nada que hacer.
     */
    public static synchronized boolean sameLooks(AnimatedModel model) {
        if (current == null || Thread.currentThread() != thread) {
            if (!DRESSED.isEmpty()) DRESSED.remove(model);
            return false;
        }
        try {
            prepare();
            if (looks == null) looks = describe(current);
            if (Arrays.equals(looks, DRESSED.get(model)) && isWhole(model)) {
                reused++;
                report();
                return true;
            }
            DRESSED.remove(model);
            started = System.nanoTime();
        } catch (Throwable t) {
            fail(t);
        }
        return false;
    }

    /** Terminó de vestirse (setModelData tiene dos versiones y una llama a la otra: se cuenta una vez). */
    public static synchronized void dressed(AnimatedModel model) {
        if (current == null || looks == null || Thread.currentThread() != thread || DRESSED.containsKey(model)) return;
        dressings++;
        nanos += System.nanoTime() - started;
        try {
            looks = describe(current); // la primera vez el juego sortea ahí lo que faltaba (pelo, textura, tinte)
            DRESSED.put(model, looks);
        } catch (Throwable t) {
            fail(t);
        }
    }

    /** @return true = ese trabajo ya está encolado y todavía no terminó. */
    public static boolean inFlight(Object job) {
        if (!on()) return false;
        try {
            prepare();
            return refCount.getInt(job) > 0;
        } catch (Throwable t) {
            fail(t);
            return false;
        }
    }

    /** El juego no lo desarmó mientras estaba guardado. */
    private static boolean isWhole(AnimatedModel model) throws Exception {
        ModelInstance body = (ModelInstance) instance.get(model);
        return body != null && body.animPlayer != null && body.animPlayer == player.get(model);
    }

    /** Todo lo que cambia cómo queda vestido. La luz, el resaltado y hacia dónde mira se ponen aparte en cada dibujo. */
    private static byte[] describe(IsoMannequin m) throws Exception {
        HumanVisual body = m.getHumanVisual();
        BUFFER.clear();
        BUFFER.putInt(System.identityHashCode(body.getModel()));
        BUFFER.putInt(System.identityHashCode(body.getModelScript()));
        BUFFER.putInt(ModelManager.instance.getTextureFlags());
        flag(Core.getInstance().isOptionSimpleClothingTextures(m.isZombie()));
        flag(m.isFemale());
        flag(m.isZombie());
        flag(m.isSkeleton());
        text(m.getAnimSetName());
        text(m.getAnimStateName());
        text(m.getPose());
        body.save(BUFFER);
        m.getItemVisuals(CLOTHES);
        for (int i = 0; i < CLOTHES.size(); i++) {
            ItemVisual item = CLOTHES.get(i);
            ClothingItem clothing = item.getClothingItem();
            flag(clothing != null && clothing.isReady()); // la que todavía se está cargando queda sin poner
        }
        CLOTHES.save(BUFFER);
        CLOTHES.clear();
        return Arrays.copyOf(BUFFER.array(), BUFFER.position());
    }

    private static void flag(boolean value) {
        BUFFER.put((byte) (value ? 1 : 0));
    }

    private static void text(String value) {
        byte[] bytes = String.valueOf(value).getBytes(StandardCharsets.UTF_8);
        BUFFER.putInt(bytes.length).put(bytes);
    }

    /** Unas pocas líneas por partida, para saber en el log cuánto evitó y cuánto costaba. */
    private static void report() {
        if (reused + dressings < nextReport) return;
        nextReport *= 4;
        note(String.format(java.util.Locale.ROOT, "maniquies: %d dibujos, %d sin volver a vestirlos (vestir uno lleva %.1f ms de procesador, mas la placa)",
            reused + dressings, reused, dressings == 0 ? 0.0 : nanos / 1e6 / dressings));
    }
}
