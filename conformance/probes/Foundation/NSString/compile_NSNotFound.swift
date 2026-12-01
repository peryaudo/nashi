// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_NSNotFound(_ r: Recorder) {
    let v: Int = NSNotFound
    _ = v
    r.record("compiled", true)
}
