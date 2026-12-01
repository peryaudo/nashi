// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_character_at_uint16(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: UInt16 = ns("abc").character(at: 1)
    let u: unichar = v
    r.record("character", Int(u))
}
