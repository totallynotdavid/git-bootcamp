import { useCallback, useEffect, useRef, useState } from "react";

// The deck and its presenter window keep the same slide over a
// BroadcastChannel. Only a local action broadcasts, so two windows never echo
// each other's moves back.
type Message = { type: "go"; index: number } | { type: "hello" };

const fromHash = (count: number) => {
  const n = Number.parseInt(location.hash.slice(1), 10);
  return n > 0 ? Math.min(count, n) - 1 : 0;
};

export function useNav(count: number) {
  const [[index, dir], setState] = useState<[number, number]>(() => [fromHash(count), 1]);
  const current = useRef(index);
  current.current = index;
  const channel = useRef<BroadcastChannel | null>(null);

  const show = useCallback(
    (next: number) =>
      setState(([cur, d]) => {
        const n = Math.max(0, Math.min(count - 1, next));
        return n === cur ? [cur, d] : [n, n > cur ? 1 : -1];
      }),
    [count],
  );

  const go = useCallback(
    (next: number) => {
      const n = Math.max(0, Math.min(count - 1, next));
      show(n);
      channel.current?.postMessage({ type: "go", index: n } satisfies Message);
    },
    [count, show],
  );

  useEffect(() => {
    const ch = new BroadcastChannel(`deck:${location.pathname}`);
    channel.current = ch;
    ch.onmessage = (e: MessageEvent<Message>) => {
      if (e.data.type === "go") show(e.data.index);
      else ch.postMessage({ type: "go", index: current.current } satisfies Message);
    };
    ch.postMessage({ type: "hello" } satisfies Message);
    return () => ch.close();
  }, [show]);

  // A typed hash or a link moves the deck. replaceState below fires no
  // hashchange, so this does not loop.
  useEffect(() => {
    const onHash = () => go(fromHash(count));
    addEventListener("hashchange", onHash);
    return () => removeEventListener("hashchange", onHash);
  }, [count, go]);

  useEffect(() => {
    history.replaceState(null, "", `${location.search}#${index + 1}`);
  }, [index]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.altKey || e.ctrlKey || e.metaKey) return;
      if (["ArrowRight", "ArrowDown", " ", "PageDown", "Enter"].includes(e.key)) go(current.current + 1);
      else if (["ArrowLeft", "ArrowUp", "PageUp", "Backspace"].includes(e.key)) go(current.current - 1);
      else if (e.key === "Home") go(0);
      else if (e.key === "End") go(count - 1);
      else return;
      e.preventDefault();
    };
    addEventListener("keydown", onKey);
    return () => removeEventListener("keydown", onKey);
  }, [count, go]);

  return { index, dir, go };
}
