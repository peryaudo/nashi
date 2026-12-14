// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_ComparisonOptions_rawValue(_ r: Recorder) {
    let _: (UInt) -> NSComparisonPredicate.Options = NSComparisonPredicate.Options.init(rawValue:)
    r.record("compiles", true)
}
