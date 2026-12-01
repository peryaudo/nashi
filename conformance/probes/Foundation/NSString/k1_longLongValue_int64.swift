// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_longLongValue_int64(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: Int64 = ns("-7").longLongValue
    r.record("longLongValue", String(v))
}
