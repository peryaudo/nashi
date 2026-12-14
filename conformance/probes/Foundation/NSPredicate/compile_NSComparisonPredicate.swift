// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSComparisonPredicate(_ r: Recorder) {
    let _: NSComparisonPredicate.Type = NSComparisonPredicate.self
    r.record("compiles", true)
}
