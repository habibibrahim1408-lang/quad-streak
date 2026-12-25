import type { Address } from "viem";
import { Flame } from "lucide-react";
import { QuadStreak079dAbi, QuadStreak079dAddress } from "../contracts";
import { chain, publicClient } from "../lib/chain";
import { DAY, G, P, T, day, gd, left, many, same, who, type Ctx, type Product, type View } from "../studio/kit";

const address = QuadStreak079dAddress[chain.id];
const load = (user: Address, at: bigint) => publicClient.readContract({ address: address!, abi: QuadStreak079dAbi, functionName: "look", args: [user, at], authorizationList: undefined });
type Data = Awaited<ReturnType<typeof load>>;
const run = (id: number, n: number, goal: string, stake: number, done: number, count: number, note: string, cheers: number) => ({ id: BigInt(id), who: P(n), goal, stake: G(stake), first: 20829n, done: BigInt(done), count: BigInt(count), cheers: BigInt(cheers), note, closed: false });
const sample: Data = { time: T, pages: 1n, bonus: G(940), perfect: 31n, today: 20833n, mine: 44n, my: run(44, 1, "Read ten pages before bed", 700, 0b1011, 3, "Finished the chapter", 6), runs: [run(44, 1, "Read ten pages before bed", 700, 0b1011, 3, "Finished the chapter", 6), run(43, 2, "Run round the pitch", 350, 0b11111, 5, "Legs gone, still did it", 11), run(42, 3, "Post one design", 1400, 0b10111, 4, "Poster number four", 3)] };

function view({ d, me, now }: Ctx<Data>): View {
  const mine = d.mine ? d.my : undefined, at = mine ? Number(d.today - mine.first) : 0, over = mine && (at > 6 || mine.count === 7n), ticked = mine && at < 7 && (mine.done >> BigInt(at)) & 1n, back = mine ? (mine.count === 7n ? mine.stake + (d.bonus / 10n < mine.stake / 5n ? d.bonus / 10n : mine.stake / 5n) : mine.stake * mine.count / 7n) : 0n;
  return {
    scene: <><p className="goal">{mine?.goal ?? "What will you do every day?"}</p><div className="flames" role="img" aria-label={mine ? many(mine.count, "day") + " of 7 done" : "Seven days waiting"}>{Array.from({ length: 7 }, (_, i) => { const lit = mine && (mine.done >> BigInt(i)) & 1n, missed = mine && !lit && i < at; return <div key={i} className={(lit ? "lit" : missed ? "off" : "") + (mine && i === at ? " today" : "")}><svg viewBox="0 0 50 66"><path className="f" d="M25 4q4 14 14 24 8 10 5 21-4 13-19 13T6 49q-3-10 5-19 3 5 6 6-2-18 8-32z" fill={lit ? "var(--accent)" : "#fff"} stroke="var(--accent)" strokeWidth="2.5" strokeDasharray={lit ? undefined : "4 4"} />{lit ? <path className="f" d="M25 30q3 9 8 14 3 12-8 13-11-1-8-13 5-4 8-14z" fill="var(--spark)" /> : null}{missed ? <path d="M17 38l16 14m0-14L17 52" stroke="var(--accent)" strokeWidth="3" /> : null}</svg>{i + 1}</div>; })}</div></>,
    stats: [["Bonus pot", gd(d.bonus)], ["Perfect weeks", String(d.perfect)], mine ? ["Saved so far", gd(mine.stake * mine.count / 7n)] : ["Running now", String(d.runs.filter((r) => !r.closed).length)]],
    title: !mine ? "Start your seven" : over ? (mine.count === 7n ? "All seven. Unreal" : "Your week is over") : ticked ? "Done for today" : "Day " + (at + 1) + ". Did you do it?", text: !mine ? "Pick one small thing and put a little G$ behind it." : over ? (mine.count === 7n ? "Everything back, plus your share of the bonus pot." : "You did " + mine.count + " of 7. Collect what you saved and go again.") : ticked ? "Next tick opens in " + left((Number(d.today) + 1) * DAY, now) + "." : "Tick it before 1am Lagos time to save " + gd(mine.stake / 7n) + ".",
    acts: [!mine && { label: "Start my seven days", done: "Day one starts now", method: "begin", fields: [{ key: "goal", label: "Every day I’ll…", kind: "text", hint: "Read ten pages" }, { key: "stake", label: "G$ behind it (7 or more)", kind: "gd", hint: "70" }], args: (f) => [f.text("goal"), f.gd("stake")], spend: (f) => f.gd("stake") }, mine && !over && !ticked && { label: "Tick today", done: "Another flame lit", method: "tick", fields: [{ key: "note", label: "How did it go?", kind: "text", hint: "Finished the chapter" }], args: (f) => [f.text("note")] }, over && { label: "Collect " + gd(back), done: "Week closed", method: "finish" }],
    list: { title: "Everyone’s runs", empty: "Nobody’s running yet.", cards: d.runs.map((r) => ({ id: String(r.id), title: r.goal, value: gd(r.stake), bar: Number(r.count) / 7, note: who(r.who, me) + (r.note ? ": “" + r.note + "”" : ""), tag: r.closed ? (r.count === 7n ? "Perfect" : "Finished") : many(r.cheers, "cheer"), tone: r.closed && r.count === 7n ? "good" : undefined, acts: [!r.closed && !same(r.who, me) && { label: "Cheer them on", done: "They’ll see it", method: "cheer", args: () => [r.id] }] })) },
  };
}

export const product: Product<Data> = { address, abi: QuadStreak079dAbi, icon: Flame, load, sample, view,
  layout: [["sheet",["scene","next","extra"]],["below",["picture","stats","words","list","how"]]],
  how: [
  "Say what you’ll do every day for seven days and put G$ behind it.",
  "Tick it off once a day with a line about how it went.",
  "Every day you tick saves a seventh of your G$.",
  "What you miss goes into the bonus pot.",
  "Do all seven and you get everything back, plus a tenth of the bonus pot, up to a fifth of what you put in."
] };
