# Worker Fix 1

A Transport Fever 3 script mod that changes the worker boost rules for
industrial workplaces.

## Mechanism

The mod wraps the base game's industry construction update function and changes
industrial `personCapacity` entries:

- Worker capacity: 40 instead of 20
- Worker boost threshold: 25 percent instead of 50 percent

With these values, 10 workers are sufficient for the industry worker boost
instead of 20 at a 40-workplace industry.

The mod does not change worker destination selection, station catchments,
arrival history, or the existing worker visitor time window.

## Installation

Copy this mod folder into the Transport Fever 3 mod directory or install it
through the in-game mod manager.

## Testing

1. Start a new game or rebuild affected industries.
2. Verify that the industry window reports 40 workplaces.
3. Confirm that 10 arriving workers activate the person-capacity boost.

## Authors

- SaarlandSaga
