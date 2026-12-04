// SPDX-License-Identifier: Apache-2.0
// G1: two NSKeyedArchivers made one after the other (both alive): == false; an instance == itself;
// hashValue read twice equal.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_g1_archiver_equality(_ r: Recorder) {
    let a = NSKeyedArchiver(requiringSecureCoding: true)
    let b = NSKeyedArchiver(requiringSecureCoding: true)
    r.record("a_equals_b", a == b)
    r.record("a_equals_a", a == a)
    r.record("hash_stable", a.hashValue == a.hashValue)
}
