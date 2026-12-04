// SPDX-License-Identifier: Apache-2.0
// B5: [String: String] bridged to NSDictionary and back with as! [String: String]: equal to the original.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_b5_round_trip_other(_ r: Recorder) {
    let original: [String: String] = ["k": "v", "\u{E9}": "e"]
    let back = (original as NSDictionary) as! [String: String]
    r.record("equal", back == original)
}
