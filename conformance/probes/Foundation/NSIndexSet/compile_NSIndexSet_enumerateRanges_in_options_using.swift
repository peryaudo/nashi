// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.enumerateRanges(in:options:using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_enumerateRanges_in_options_using(_ r: Recorder) {
    let f: (NSIndexSet, NSRange) -> Void = { $0.enumerateRanges(in: $1, options: [], using: { _, _ in }) }
    _ = f
    r.record("compiled", true)
}
