// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_init_rawValue_unnamed_bit(_ r: Recorder) {
    let v = NSString.CompareOptions(rawValue: 1 << 20)
    r.record("rawValue", Int(v.rawValue))
}
