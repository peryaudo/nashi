// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_init_cString_encoding(_ r: Recorder) {
    let f: (UnsafePointer<CChar>, UInt) -> NSString? = NSString.init(cString:encoding:)
    _ = f
    r.record("compiled", true)
}
