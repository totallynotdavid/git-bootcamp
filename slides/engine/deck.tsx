import { AnimatePresence, motion } from "motion/react";
import { useEffect, useState } from "react";
import { EASE } from "./motion";
import { useNav } from "./nav";
import { type Deck, SlideView } from "./slides";
import { Stage } from "./stage";

function openPresenter() {
  open(`${location.pathname}?presenter${location.hash}`, "presenter", "popup,width=1400,height=860");
}

// The view the room sees.
export function Audience({ deck }: { deck: Deck }) {
  const count = deck.slides.length;
  const { index, dir, go } = useNav(count);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.altKey || e.ctrlKey || e.metaKey) return;
      const key = e.key.toLowerCase();
      if (key === "p") openPresenter();
      else if (key === "f") document.documentElement.requestFullscreen?.();
    };
    addEventListener("keydown", onKey);
    return () => removeEventListener("keydown", onKey);
  }, []);

  return (
    <>
      <div
        className="audience"
        onClick={(e) => {
          if ((e.target as Element).closest("a, button")) return;
          go(e.clientX > innerWidth / 2 ? index + 1 : index - 1);
        }}
      >
        <Stage>
          <AnimatePresence initial={false} custom={dir} mode="popLayout">
            <motion.div
              key={index}
              className="layer"
              custom={dir}
              variants={{
                enter: (d: number) => ({ opacity: 0, x: d * 60, filter: "blur(6px)" }),
                center: { opacity: 1, x: 0, filter: "blur(0px)" },
                exit: (d: number) => ({ opacity: 0, x: d * -60, filter: "blur(6px)" }),
              }}
              initial="enter"
              animate="center"
              exit="exit"
              transition={{ duration: 0.5, ease: EASE }}
            >
              <SlideView deck={deck} index={index} />
            </motion.div>
          </AnimatePresence>
          <motion.div
            className="progress"
            animate={{ width: `${((index + 1) / count) * 100}%` }}
            transition={{ duration: 0.5, ease: EASE }}
          />
        </Stage>
      </div>
      <div className="hud">
        <span>
          {index + 1} / {count}
        </span>
        <button type="button" onClick={openPresenter}>
          P presenter
        </button>
        <button type="button" onClick={() => document.documentElement.requestFullscreen?.()}>
          F full screen
        </button>
        <button type="button" onClick={() => print()}>
          PDF
        </button>
      </div>
      <div className="print">
        {deck.slides.map((_, k) => (
          <SlideView key={k} deck={deck} index={k} />
        ))}
      </div>
    </>
  );
}

const clock = (ms: number) => {
  const s = Math.floor(ms / 1000);
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
};

// The speaker's window: this slide, the next one, the notes and a timer.
export function Presenter({ deck }: { deck: Deck }) {
  const count = deck.slides.length;
  const { index } = useNav(count);
  const [start, setStart] = useState(() => Date.now());
  const [now, setNow] = useState(() => Date.now());

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(timer);
  }, []);

  const notes = deck.slides[index].notes;
  return (
    <div className="presenter">
      <header>
        <span>
          {index + 1} / {count}
        </span>
        <button type="button" title="Restart the timer" onClick={() => setStart(Date.now())}>
          {clock(now - start)}
        </button>
        <span>{new Date(now).toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" })}</span>
      </header>
      <Stage className="current">
        <SlideView key={index} deck={deck} index={index} />
      </Stage>
      <div className="side">
        <Stage className="next">
          {index + 1 < count ? <SlideView key={index + 1} deck={deck} index={index + 1} /> : <div className="end">End of the deck</div>}
        </Stage>
        <div className="notes">{notes.length > 0 ? notes : <p className="none">No notes for this slide.</p>}</div>
      </div>
    </div>
  );
}
