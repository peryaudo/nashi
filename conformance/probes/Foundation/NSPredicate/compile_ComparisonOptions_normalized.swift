// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options.normalized.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ComparisonOptions_normalized(_ r: Recorder) {
    let _: () -> NSComparisonPredicate.Options = { NSComparisonPredicate.Options.normalized }
    r.record("compiles", true)
}
