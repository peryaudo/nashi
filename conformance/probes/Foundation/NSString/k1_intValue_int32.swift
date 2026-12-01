// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_intValue_int32(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: Int32 = ns("-7").intValue
    r.record("intValue", Int(v))
}
