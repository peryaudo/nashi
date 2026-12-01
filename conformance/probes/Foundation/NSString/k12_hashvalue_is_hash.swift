// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k12_hashvalue_is_hash(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a = ns("abc")
    r.record("equal", a.hashValue == a.hash)
}
