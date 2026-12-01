// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_const_NSUTF16StringEncoding(_ r: Recorder) {
    let v: UInt = NSUTF16StringEncoding
    _ = v
    r.record("compiled", true)
}
