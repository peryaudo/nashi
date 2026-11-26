// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class conforms to CustomCombineIdentifierConvertible without declaring the property.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_CustomCombineIdentifierConvertible_class_default(_ r: Recorder) {
    final class Tagged: CustomCombineIdentifierConvertible {}
    let read: (Tagged) -> CombineIdentifier = { $0.combineIdentifier }
    _ = read
    r.record("compiles", true)
}
