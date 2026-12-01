// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k12_hashvalue_and_equatable_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a = ns("Zebra")
    let b: NSString = ns("Zebra")
    let c: NSString = ns("zebra")
    r.record("hashValue_equals_hash", a.hashValue == a.hash)
    r.record("equal_same_text", a == b)
    r.record("equal_other_text", a == c)
}
