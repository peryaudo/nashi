// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_rawValue(_ r: Recorder) {
    let _: (NSComparisonPredicate.Operator) -> UInt = { $0.rawValue }
    r.record("compiles", true)
}
