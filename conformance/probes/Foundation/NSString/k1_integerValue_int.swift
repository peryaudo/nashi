// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_integerValue_int(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: Int = ns("-7").integerValue
    r.record("integerValue", v)
}
