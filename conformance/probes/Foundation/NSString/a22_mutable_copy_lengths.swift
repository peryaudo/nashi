// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_mutable_copy_lengths(_ r: Recorder) {
    let lengths = [0, 7, 8, 12, 16]
    r.record("lengths", lengths)
    r.record("is_mutable", lengths.map { (NSMutableString(string: String(repeating: "a", count: $0)).copy() as! NSString) is NSMutableString })
}
