// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_init_region_in(_ r: Recorder) {
    let f: (Range<String.Index>, String) -> NSRange = NSRange.init(_:in:)
    let g: (ClosedRange<String.Index>, Substring) -> NSRange = NSRange.init(_:in:)
    _ = f
    _ = g
    r.record("compiled", true)
}
