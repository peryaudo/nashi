// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_floatValue_float(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: Float = ns("2.5").floatValue
    r.record("floatValue", String(v))
}
