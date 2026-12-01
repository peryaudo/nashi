// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_const_NSUTF32LittleEndianStringEncoding(_ r: Recorder) {
    let v: UInt = NSUTF32LittleEndianStringEncoding
    _ = v
    r.record("compiled", true)
}
