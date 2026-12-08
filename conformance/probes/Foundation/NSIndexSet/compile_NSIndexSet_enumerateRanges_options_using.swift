// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.enumerateRanges(options:using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_enumerateRanges_options_using(_ r: Recorder) {
    let f: (NSIndexSet) -> Void = { $0.enumerateRanges(options: [], using: { _, _ in }) }
    _ = f
    r.record("compiled", true)
}
