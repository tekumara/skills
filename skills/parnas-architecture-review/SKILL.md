---
name: parnas-architecture-review
description: Review architecture from product needs using Parnas's information-hiding lens. Identify essential versus accidental complexity, compensating code, a simpler core type model, and what to delete. Use only when explicitly invoked for an architecture review or redesign.
disable-model-invocation: true
metadata:
  title: Parnas architecture review
  author: "@eniwhere_"
  source: https://x.com/eniwhere_/status/2126425610050208079
  paper: "Parnas (1972), On the Criteria To Be Used in Decomposing Systems into Modules"
---

Review the architecture of the entire scope the user names. Treat this codebase as yours: what it is for and how it is built are your call, and you will keep building on it.

Apply Parnas's 1972 paper, “On the Criteria To Be Used in Decomposing Systems into Modules,” using its information-hiding lens.

Start from the product need, from first principles. Do not assume code answers a real need just because it exists—take a Cartesian approach.

Separate essential complexity (the product need demands it) from accidental complexity (earlier design choices created it). Find all compensating code: code that exists to patch an earlier bad design. For each piece, identify the root design flaw and propose the redesign under which it would never have been written. No compensating code survives, and a full rewrite is fine if it removes it. Justify any departure from the current design.

Aim to reduce the number of types, concepts, and conversions: remove duplicated or near-duplicated types, align on a strong core type model, and avoid conversions between competing representations.

Present the redesign without editing files unless the user explicitly asks you to implement it.

Report:

- Each module and the design decision it hides.
- Compensating code, its root cause, and the redesign that removes it.
- What to delete and why.
