// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_func_NSEqualRanges(_ r: Recorder) {
    let f: (NSRange, NSRange) -> Bool = NSEqualRanges
    _ = f
    r.record("compiled", true)
}
