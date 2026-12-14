// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options.caseInsensitive.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ComparisonOptions_caseInsensitive(_ r: Recorder) {
    let _: () -> NSComparisonPredicate.Options = { NSComparisonPredicate.Options.caseInsensitive }
    r.record("compiles", true)
}
