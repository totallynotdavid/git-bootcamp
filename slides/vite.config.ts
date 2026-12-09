import { readdirSync, existsSync } from "node:fs";
import { join } from "node:path";
import mdx from "@mdx-js/rollup";
import rehypeShiki from "@shikijs/rehype";
import react from "@vitejs/plugin-react";
import remarkGfm from "remark-gfm";
import { defineConfig } from "vite";
import { remarkRun } from "./engine/run.ts";

const root = import.meta.dirname;

// The index page and one page per deck, a directory holding slides.mdx.
const decks = readdirSync(root).filter((dir) => existsSync(join(root, dir, "slides.mdx")));
const pages = Object.fromEntries([
  ["index", join(root, "index.html")],
  ...decks.map((dir) => [dir, join(root, dir, "index.html")]),
]);

export default defineConfig({
  // Relative asset URLs let the build serve from any path, such as a GitHub
  // Pages project site.
  base: "./",
  plugins: [
    {
      enforce: "pre",
      ...mdx({
        remarkPlugins: [remarkGfm, remarkRun],
        rehypePlugins: [[rehypeShiki, { theme: "github-light" }]],
      }),
    },
    react({ include: /\.(mdx|tsx|ts)$/ }),
  ],
  build: { rolldownOptions: { input: pages } },
});
