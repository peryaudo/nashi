// SPDX-License-Identifier: Apache-2.0
// Compile probe: the requirement combineIdentifier is a CombineIdentifier.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_CustomCombineIdentifierConvertible_combineIdentifier(_ r: Recorder) {
    let read: (any CustomCombineIdentifierConvertible) -> CombineIdentifier = { $0.combineIdentifier }
    _ = read
    r.record("compiles", true)
}
