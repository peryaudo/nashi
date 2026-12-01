// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_const_NSASCIIStringEncoding(_ r: Recorder) {
    let v: UInt = NSASCIIStringEncoding
    _ = v
    r.record("compiled", true)
}
