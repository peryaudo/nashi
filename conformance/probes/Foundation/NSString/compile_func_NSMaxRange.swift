// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_func_NSMaxRange(_ r: Recorder) {
    let f: (NSRange) -> Int = NSMaxRange
    _ = f
    r.record("compiled", true)
}
