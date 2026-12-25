import { describe, expect, it } from "vitest";

import * as entry from "./index.js";

// Placeholder: proves Vitest runs in this package. Replace with real tests
// once the package has a public API.
describe("@tensegritykit/eval", () => {
  it("loads its entry point", () => {
    expect(entry).toBeTypeOf("object");
  });
});
