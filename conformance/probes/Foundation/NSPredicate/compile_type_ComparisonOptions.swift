// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_type_ComparisonOptions(_ r: Recorder) {
    let _: NSComparisonPredicate.Options.Type = NSComparisonPredicate.Options.self
    r.record("compiles", true)
}
