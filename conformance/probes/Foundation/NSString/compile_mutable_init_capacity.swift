// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_mutable_init_capacity(_ r: Recorder) {
    let f: (Int) -> NSMutableString = NSMutableString.init(capacity:)
    _ = f
    r.record("compiled", true)
}
