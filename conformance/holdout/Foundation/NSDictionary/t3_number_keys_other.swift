// SPDX-License-Identifier: Apache-2.0
// T3: description of a dictionary with NSNumber keys [20, -4, 7, 11]: the exact string.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t3_number_keys_other(_ r: Recorder) {
    let keys: [Int] = [20, -4, 7, 11]
    let d = NSDictionary(objects: keys.map { str("v\($0)") }, forKeys: keys.map { num($0) })
    r.record("text", d.description)
}
