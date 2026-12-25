#!/bin/bash
# The picture launches, in order. Stops at the first refused one.
R="$(dirname "$0")/run.sh"
"$R" shots product '-renderer painter -pulse 0' &&
"$R" shots none-as-loop '-renderer painter -pulse 0 -clip-state none-as-loop' &&
"$R" shots onebox-as-loop '-renderer painter -pulse 0 -clip-state onebox-as-loop' &&
"$R" shots bound0 '-renderer painter -pulse 0 -most-runs 0' &&
"$R" shots unbounded '-renderer painter -pulse 0 -most-runs 1000000' &&
"$R" shots product-2 '-renderer painter -pulse 0'
