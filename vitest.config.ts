import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    // Only source tests: `tsc -b` also emits compiled copies into dist/.
    include: ["packages/*/src/**/*.test.ts"],
  },
});
