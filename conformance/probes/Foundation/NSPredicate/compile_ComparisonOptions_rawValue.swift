// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ComparisonOptions_rawValue(_ r: Recorder) {
    let _: (NSComparisonPredicate.Options) -> UInt = { $0.rawValue }
    r.record("compiles", true)
}
