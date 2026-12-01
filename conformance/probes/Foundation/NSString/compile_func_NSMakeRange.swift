// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_func_NSMakeRange(_ r: Recorder) {
    let f: (Int, Int) -> NSRange = NSMakeRange
    _ = f
    r.record("compiled", true)
}
