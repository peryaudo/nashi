<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes gaps

The area is judged on the Nashi target. Two public probes fail there; both stay
unskipped:

- `compile_CGContext_beginTransparencyLayer_auxiliaryInfo`
- `compile_CGContext_beginTransparencyLayer_in_auxiliaryInfo`

Each imports the module `CoreFoundation`, which the target lacks, to name
`CFDictionary`. CoreGraphics declares that type on the target, so a probe without
the import would compile; only a change of the probes can settle this. The
members themselves are implemented.

Behavior that no golden covers is listed under "Not probed" in the
[spec memo](../../spec/CoreGraphics/BlendModes.md#not-probed), including blend
modes on gray bitmaps, which end the process as unimplemented.
