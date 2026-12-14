// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.customSelector.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_customSelector(_ r: Recorder) {
    let _: (NSComparisonPredicate) -> Selector? = { $0.customSelector }
    r.record("compiles", true)
}
