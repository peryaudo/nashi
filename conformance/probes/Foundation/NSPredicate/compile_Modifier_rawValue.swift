// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Modifier_rawValue(_ r: Recorder) {
    let _: (NSComparisonPredicate.Modifier) -> UInt = { $0.rawValue }
    r.record("compiles", true)
}
