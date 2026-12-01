// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_init_utf8String(_ r: Recorder) {
    let f: (UnsafePointer<CChar>) -> NSString? = NSString.init(utf8String:)
    _ = f
    r.record("compiled", true)
}
