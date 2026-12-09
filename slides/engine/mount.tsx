import "@fontsource-variable/inter";
import "@fontsource-variable/jetbrains-mono";
import "./styles.css";
import type { MDXContent } from "mdx/types";
import { createRoot } from "react-dom/client";
import { Audience, Presenter } from "./deck";
import { deckFromMdx } from "./slides";

// A deck page calls this with its slides.mdx.
export function mount(content: MDXContent) {
  const deck = deckFromMdx(content);
  const presenter = new URLSearchParams(location.search).has("presenter");
  const root = document.getElementById("root");
  if (!root) throw new Error("the page has no #root element");
  createRoot(root).render(presenter ? <Presenter deck={deck} /> : <Audience deck={deck} />);
}
