// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_Operator_rawValue(_ r: Recorder) {
    let _: (UInt) -> NSComparisonPredicate.Operator? = NSComparisonPredicate.Operator.init(rawValue:)
    r.record("compiles", true)
}
