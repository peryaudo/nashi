// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_const_NSMacOSRomanStringEncoding(_ r: Recorder) {
    let v: UInt = NSMacOSRomanStringEncoding
    _ = v
    r.record("compiled", true)
}
