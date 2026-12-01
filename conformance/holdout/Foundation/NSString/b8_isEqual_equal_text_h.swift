// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b8_isEqual_equal_text_h(_ r: Recorder) {
    let a: String = "xyz"
    let b: String = "xyz"
    let any: Any? = b
    r.record("isEqual", (a as NSString).isEqual(any))
}
