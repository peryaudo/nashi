// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_options_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSString.CompareOptions = NSString.CompareOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
