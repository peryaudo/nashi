// SPDX-License-Identifier: Apache-2.0
// X10: hash and isEqual of another NSMutableArray through a protocol-typed constant after add.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_x10_protocol_mutable_add_other(_ r: Recorder) {
    let m = NSMutableArray(array: ["m"])
    let o: NSObjectProtocol = m
    m.add("n o")
    r.record("hash_agrees", o.hash == m.hash)
    r.record("is_equal_new", o.isEqual(NSArray(array: ["m", "n o"])))
    r.record("is_equal_old", o.isEqual(NSArray(array: ["m"])))
}
