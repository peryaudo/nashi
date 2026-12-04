// SPDX-License-Identifier: Apache-2.0
// B5: [String: Int] bridged to NSDictionary and back with as! [String: Int]: equal to the original.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_b5_round_trip(_ r: Recorder) {
    let original: [String: Int] = ["a": 1, "b": 2, "c": 3]
    let back = (original as NSDictionary) as! [String: Int]
    r.record("equal", back == original)
}
