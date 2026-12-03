// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a1_init_is_mutable(_ r: Recorder) {
    let x = NSString()
    r.record("is_mutable", x is NSMutableString)
    r.record("as_mutable", (x as? NSMutableString) != nil)
}
