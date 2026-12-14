// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options.diacriticInsensitive.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ComparisonOptions_diacriticInsensitive(_ r: Recorder) {
    let _: () -> NSComparisonPredicate.Options = { NSComparisonPredicate.Options.diacriticInsensitive }
    r.record("compiles", true)
}
