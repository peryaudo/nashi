// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_const_NSUnicodeStringEncoding(_ r: Recorder) {
    let v: UInt = NSUnicodeStringEncoding
    _ = v
    r.record("compiled", true)
}
