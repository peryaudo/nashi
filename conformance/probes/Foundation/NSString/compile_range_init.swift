// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_init(_ r: Recorder) {
    let f: () -> NSRange = NSRange.init
    _ = f
    r.record("compiled", true)
}
