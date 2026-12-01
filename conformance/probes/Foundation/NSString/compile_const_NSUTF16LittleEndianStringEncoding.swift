// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_const_NSUTF16LittleEndianStringEncoding(_ r: Recorder) {
    let v: UInt = NSUTF16LittleEndianStringEncoding
    _ = v
    r.record("compiled", true)
}
