<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/RecordedGeometry

This baseline exercises the geometry conversion of `Recorder.record` in the
simulator host. The contract is in [ProbeKit's README](../../../conformance/ProbeKit/README.md).
The public geometry types and their initializers are documented in the
[Geometry memo](Geometry.md). The recorded representation is a ProbeKit contract.

The public `geometry_values` probe passes actual `CGPoint`, `CGSize` and `CGRect`
values to `record`, including arrays, dictionaries, populated optionals and typed
nil optionals. Arrays and dictionaries of optional geometry also exercise the
recursive conversion of both populated and nil values. All records use the
ordinary `value` comparison kind.

The contract calls for the flat arrays `[1.25, -2.5]`, `[3.5, 4.25]` and
`[-1, 2, 3, 4]` for the point, size and rectangle, respectively. Each contained
value has the same flat representation inside its enclosing collection, a
populated optional records its contents, and nil records JSON null. In
particular, the rectangle must have four scalar elements. The oracle golden
from this baseline is needed to verify that the simulator host fulfills the
contract.
