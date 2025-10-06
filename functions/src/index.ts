// Cloud Functions — coins, classements, RevenueCat webhook
import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';
import * as crypto from 'crypto';

admin.initializeApp();
const db = admin.firestore();

/**
 * Quand une tâche est marquée "done", on crédite des coins, on met à jour la streak
 * et on incrémente les classements (semaine + mois). Anti-doublon 2 minutes.
 * Attend un event: { taskId, roomId, memberId, effort?, createdAt, action: 'done' }
 */
export const onTaskEvent = functions.firestore
  .document('households/{hid}/task_events/{eid}')
  .onCreate(async (snap, ctx) => {
    const { hid } = ctx.params as { hid: string };
    const ev = snap.data() as any;
    if (!ev || ev.action !== 'done') return;

    const { taskId, roomId, memberId } = ev;
    if (!taskId || !roomId || !memberId) return;

    // Anti-abus: même membre, même tâche en < 2 minutes => ignore
    const twoMinAgo = admin.firestore.Timestamp.fromMillis(Date.now() - 120000);
    const dup = await db.collection(`households/${hid}/task_events`)
      .where('taskId', '==', taskId)
      .where('memberId', '==', memberId)
      .where('createdAt', '>', twoMinAgo)
      .get();
    if (!dup.empty && dup.size > 1) return;

    const taskRef = db.doc(`households/${hid}/rooms/${roomId}/tasks/${taskId}`);
    const taskSnap = await taskRef.get();
    const task = taskSnap.data() || {};
    const effort = Number(task.effort ?? ev.effort ?? 1);

    await db.runTransaction(async (tx) => {
      const memberRef = db.doc(`households/${hid}/members/${memberId}`);
      const memberSnap = await tx.get(memberRef);
      const member = memberSnap.data() || {};

      // Calcul streak
      const now = new Date();
      const todayKey = now.toISOString().slice(0,10);
      const lastActive = member.lastActive?.toDate ? member.lastActive.toDate() : null;
      const lastKey = lastActive ? lastActive.toISOString().slice(0,10) : null;

      let newStreak = 1;
      if (lastKey === todayKey) {
        newStreak = member.streak || 0;
      } else if (lastActive && daysBetween(lastActive, now) === 1) {
        newStreak = (member.streak || 0) + 1;
      }

      // Coins = base * effort * (1 + bonus série max 20%)
      const base = 5;
      const bonus = Math.min(newStreak * 0.02, 0.20);
      const coins = Math.round(base * effort * (1 + bonus));

      // MAJ membre
      tx.set(memberRef, {
        coins: admin.firestore.FieldValue.increment(coins),
        streak: newStreak,
        lastActive: admin.firestore.FieldValue.serverTimestamp(),
      }, { merge: true });

      // MAJ tâche (dernière exécution)
      tx.set(taskRef, { lastDoneAt: admin.firestore.FieldValue.serverTimestamp() }, { merge: true });

      // MAJ classements
      const pidW = periodIdWeek(now);
      const pidM = periodIdMonth(now);
      const lbWRef = db.doc(`households/${hid}/leaderboards/${pidW}`);
      const lbMRef = db.doc(`households/${hid}/leaderboards/${pidM}`);
      tx.set(lbWRef, { scoreboard: { [memberId]: admin.firestore.FieldValue.increment(effort) }, updatedAt: admin.firestore.FieldValue.serverTimestamp() }, { merge: true });
      tx.set(lbMRef, { scoreboard: { [memberId]: admin.firestore.FieldValue.increment(effort) }, updatedAt: admin.firestore.FieldValue.serverTimestamp() }, { merge: true });
    });
  });

function daysBetween(a: Date, b: Date) { return Math.round((b.getTime()-a.getTime())/86400000); }
function isoWeek(date: Date) {
  const tmp = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
  const dayNum = tmp.getUTCDay() || 7;
  tmp.setUTCDate(tmp.getUTCDate() + 4 - dayNum);
  const yearStart = new Date(Date.UTC(tmp.getUTCFullYear(),0,1));
  return Math.ceil((((tmp.getTime()-yearStart.getTime())/86400000)+1)/7);
}
function periodIdWeek(d: Date) { return `${d.getUTCFullYear()}-W${String(isoWeek(d)).padStart(2,'0')}`; }
function periodIdMonth(d: Date) { return `${d.getUTCFullYear()}-${String(d.getUTCMonth()+1).padStart(2,'0')}`; }

/**
 * Webhook RevenueCat — met à jour households/{hid}.premium
 * Renseignez l'URL de cette Function dans le Dashboard RevenueCat.
 */
    const appUserId = body.app_user_id || body.event?.app_user_id || '';
    if (typeof appUserId !== 'string' || !appUserId.startsWith('household_')) {
      res.status(200).send('ignored'); return;
    }
    const hid = appUserId.replace('household_', '');
    const eventType = body.event?.type || 'UNKNOWN';
    const expirationMs = Number(body.event?.entitlement?.expiration_at_ms ?? body.entitlement?.expiration_at_ms ?? 0);
    const active = ['INITIAL_PURCHASE', 'RENEWAL', 'UNCANCELLATION'].includes(eventType) || (expirationMs > Date.now());

    await db.doc(`households/${hid}`).set({
      premium: !!active,
      premiumStatus: eventType,
      premiumUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
      premiumExpirationAt: expirationMs ? admin.firestore.Timestamp.fromMillis(expirationMs) : admin.firestore.FieldValue.delete()
    }, { merge: true });

    res.status(200).send('ok');
  } catch (e) {
    console.error(e);
    res.status(200).send('error');
  }
});

export const ping = functions.https.onRequest((_req, res) => res.status(200).send('ok'));

export const rcWebhook = functions.https.onRequest(async (req, res) => {
  try {
    const secret = process.env.RC_WEBHOOK_SECRET || (functions.config().rc && functions.config().rc.webhook_secret) || '';
    const sig = (req.header('X-Signature') || req.header('X-Webhook-Signature') || '').toString();
    if (secret && sig) {
      const h = crypto.createHmac('sha256', secret).update(req.rawBody).digest('hex');
      const ok = crypto.timingSafeEqual(Buffer.from(h), Buffer.from(sig));
      if (!ok) {
        console.warn('Invalid RevenueCat signature');
        return res.status(401).send('invalid signature');
      }
    }

    const ev = req.body as any;
    const appUserId: string = ev?.app_user_id || ev?.event?.app_user_id || '';
    if (!appUserId.startsWith('household_')) {
      console.warn('Unexpected app_user_id', appUserId);
      res.status(200).send('ignored');
      return;
    }
    const hid = appUserId.replace('household_', '');
    const t = (ev?.event?.type || ev?.type || '').toUpperCase();
    const makePremium = ['INITIAL_PURCHASE','RENEWAL','UNCANCELLATION','NON_RENEWING_PURCHASE'].includes(t);
    await db.doc(`households/${hid}`).set({ premium: makePremium, premiumUpdatedAt: admin.firestore.FieldValue.serverTimestamp() }, { merge: true });
    res.status(200).send('ok');
  } catch (e) {
    console.error(e);
    res.status(200).send('ok');
  }
});
