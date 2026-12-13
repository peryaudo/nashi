// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_init_nsrange_in_substring(_ r: Recorder) {
    let f: (NSRange, Substring) -> Range<String.Index>? = { Range($0, in: $1) }
    _ = f
    r.record("compiled", true)
}
