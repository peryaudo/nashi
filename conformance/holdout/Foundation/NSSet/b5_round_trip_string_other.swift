// SPDX-License-Identifier: Apache-2.0
// B5: a Set<String> of one bridged to NSSet and back with as! Set<String>: equal to the original.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b5_round_trip_string_other(_ r: Recorder) {
    let v: Set<String> = ["only"]
    let back = (v as NSSet) as! Set<String>
    r.record("equal", back == v)
}
