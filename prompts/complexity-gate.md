---
description: Gate scope-expanding complexity for speculative race or security edge cases
argument-hint: "[change or proposal]"
---

Assess $ARGUMENTS (or the current proposed change if omitted) for robustness work that would add complexity to handle a speculative or vanishingly unlikely race or security edge case.

Do not silently expand scope. Before implementing any such mitigation, explain:

- **Concrete failure mode:** what triggers it, what state or asset is affected, and what the consequence is. Avoid vague claims such as “this could race” without a specific scenario.
- **Likelihood:** how plausible it is in this context, including the evidence and assumptions behind the estimate. Say when it is unknown.
- **Complexity cost:** what additional states, branches, synchronization, testing, or maintenance the mitigation introduces.
- **Recommendation:** implement now, use a simpler mitigation, defer, or omit.

Present this assessment to the user and get their explicit buy-in before adding the complexity. Continue with the rest of the requested work where practical while awaiting that decision. If the risk is not speculative, or the safeguard is a standard and proportionate response to a concrete high-impact threat, explain the trade-off rather than using this gate to dismiss it. If the user declines, do not add the mitigation; mention residual risk only when it is material.

