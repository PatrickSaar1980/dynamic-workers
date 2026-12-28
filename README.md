# Worker Fix 1

A Transport Fever 3 script mod that strengthens industrial workplaces as worker
destinations. It is intended to counter the late-game decline in workers
assigned to industries.

## Mechanism

The mod wraps the base game's `makeIndustryUpdateFn` function. When an industry
construction is generated, the resulting industrial `personCapacity` receives
a configurable `destinationWeight` instead of the base game's fixed value `2.0`.

Available weights:

- 2.0 (base game default)
- 4.0
- 8.0 (default)
- 16.0

The mod does not change worker arrival logs or the 50 percent boost threshold.
It only makes industrial destinations more attractive to the engine's existing
worker target selection.

## Installation

Copy this mod folder into the Transport Fever 3 mod directory or install it
through the in-game mod manager.

## Testing

1. Use a comparable save before and after the change.
2. Compare industries in Worker Diagnostics.
3. Record assigned workers and arrived workers.
4. Start with weight 8.0, then test 4.0 or 16.0 if needed.

## Authors

- SaarlandSaga
