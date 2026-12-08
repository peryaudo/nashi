// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.enumerate(in:options:using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_enumerate_in_options_using(_ r: Recorder) {
    let f: (NSIndexSet, NSRange) -> Void = { $0.enumerate(in: $1, options: [], using: { _, _ in }) }
    _ = f
    r.record("compiled", true)
}
