// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_func_NSUnionRange(_ r: Recorder) {
    let f: (NSRange, NSRange) -> NSRange = NSUnionRange
    _ = f
    r.record("compiled", true)
}
