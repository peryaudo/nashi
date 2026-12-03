// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_mutable_init_string_lengths_digits_h(_ r: Recorder) {
    let lengths = Array(0...16)
    r.record("is_mutable", lengths.map { n in NSString(string: String((0..<n).map { Character(String($0 % 10)) })) is NSMutableString })
}
