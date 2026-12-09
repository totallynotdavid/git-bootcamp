import type { MDXContent } from "mdx/types";
import { Children, isValidElement, type ReactElement, type ReactNode } from "react";
import { Bytes } from "./bytes";
import { Graph } from "./graph";
import { R } from "./motion";

export type Slide = { kind: "cover" | "section" | "content"; body: ReactElement[]; notes: ReactNode[] };
export type Deck = { title: ReactNode; slides: Slide[] };

// `---` in the MDX source. It separates slides and never renders.
function Break() {
  return null;
}

// Speaker notes. The presenter window shows them, the slide does not.
export function Notes(_: { children: ReactNode }) {
  return null;
}

// A slide whose only content is a section title, on a dark background.
export function Section({ children }: { children: ReactNode }) {
  return <h1 className="section-title">{children}</h1>;
}

// Markdown inside a JSX element becomes several sibling blocks, so each column
// is its own element. `split` sets the grid tracks, as in "2fr 3fr".
export function Columns({ children, split }: { children: ReactNode; split?: string }) {
  return (
    <div className="columns" style={split ? { gridTemplateColumns: split } : undefined}>
      {children}
    </div>
  );
}

export function Col({ children }: { children: ReactNode }) {
  return <div className="col">{children}</div>;
}

export function Callout({ title, children }: { title?: ReactNode; children: ReactNode }) {
  return (
    <aside className="callout">
      {title && <b>{title}</b>}
      {children}
    </aside>
  );
}

const components = { hr: Break, Notes, Section, Columns, Col, Callout, Graph, Bytes };

function kindOf(first: ReactElement | undefined): Slide["kind"] {
  if (first?.type === "h1") return "cover";
  if (first?.type === Section) return "section";
  return "content";
}

// An MDX file compiles to one fragment of its top-level elements, and its
// content uses no hooks, so calling it outside render yields those elements.
// Each run of elements between two `---` is a slide. The first heading names
// the deck.
export function deckFromMdx(content: MDXContent): Deck {
  const root = content({ components }) as ReactElement<{ children?: ReactNode }>;
  const groups: ReactElement[][] = [[]];
  for (const el of Children.toArray(root.props.children)) {
    if (!isValidElement(el)) continue;
    if (el.type === Break) groups.push([]);
    else groups[groups.length - 1].push(el);
  }
  const slides = groups
    .filter((g) => g.length > 0)
    .map((g): Slide => {
      const notes = g.filter((el) => el.type === Notes).map((el) => (el.props as { children: ReactNode }).children);
      const body = g.filter((el) => el.type !== Notes);
      return { kind: kindOf(body[0]), body, notes };
    });
  const cover = slides.find((s) => s.kind === "cover")?.body[0] as ReactElement<{ children?: ReactNode }> | undefined;
  return { title: cover?.props.children ?? "", slides };
}

// One slide at its native 1600x900. The caller scales it.
export function SlideView({ deck, index }: { deck: Deck; index: number }) {
  const slide = deck.slides[index];
  return (
    <section className={`slide ${slide.kind}`}>
      <div className="body">
        {slide.body.map((el, k) => (
          <R key={k} i={k}>
            {el}
          </R>
        ))}
      </div>
      {slide.kind === "content" && (
        <footer>
          <span>{deck.title}</span>
          <span>{String(index + 1).padStart(2, "0")}</span>
        </footer>
      )}
    </section>
  );
}
