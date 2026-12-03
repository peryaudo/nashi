// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_mutable_init_string_lengths(_ r: Recorder) {
    let lengths = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 20, 30]
    r.record("lengths", lengths)
    r.record("is_mutable", lengths.map { NSString(string: String(repeating: "a", count: $0)) is NSMutableString })
}
