import { motion, type Variants } from "motion/react";
import type { ReactNode } from "react";

export const EASE = [0.22, 1, 0.36, 1] as const;

const reveal: Variants = {
  hidden: { opacity: 0, y: 22, filter: "blur(8px)" },
  show: (i: number = 0) => ({
    opacity: 1,
    y: 0,
    filter: "blur(0px)",
    transition: { duration: 0.6, ease: EASE, delay: 0.06 + i * 0.06 },
  }),
};

// Reveals its children, `i` steps after the slide appears.
export function R({ i = 0, children, className }: { i?: number; children?: ReactNode; className?: string }) {
  return (
    <motion.div className={className} variants={reveal} custom={i} initial="hidden" animate="show">
      {children}
    </motion.div>
  );
}
