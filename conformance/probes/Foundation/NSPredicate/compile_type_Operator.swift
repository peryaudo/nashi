// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_type_Operator(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator.Type = NSComparisonPredicate.Operator.self
    r.record("compiles", true)
}
