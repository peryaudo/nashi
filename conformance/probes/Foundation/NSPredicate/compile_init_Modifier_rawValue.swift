// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_Modifier_rawValue(_ r: Recorder) {
    let _: (UInt) -> NSComparisonPredicate.Modifier? = NSComparisonPredicate.Modifier.init(rawValue:)
    r.record("compiles", true)
}
