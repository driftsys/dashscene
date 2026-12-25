#!/bin/bash
# The first launches after the installation, the refused arguments, then the pictures.
R="$(dirname "$0")/run.sh"
"$R" first first-painter '-renderer painter -pulse 0.5' && "$R" first first-canvas '-renderer canvas -pulse 0.5' &&
"$R" refuse refuse-most '-renderer painter -pulse 0 -most-runs abc' &&
"$R" refuse refuse-clip '-renderer painter -pulse 0 -clip-state foo' && "$(dirname "$0")/pictures.sh"
echo "start.sh exit $?"
