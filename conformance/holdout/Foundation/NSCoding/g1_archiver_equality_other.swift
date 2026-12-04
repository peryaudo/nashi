// SPDX-License-Identifier: Apache-2.0
// G1: as the public probe g1_archiver_equality, with archivers from
// init(requiringSecureCoding: false): == of two (both alive), == of one with itself, and
// hashValue read twice.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_g1_archiver_equality_other(_ r: Recorder) {
    let a = NSKeyedArchiver(requiringSecureCoding: false)
    let b = NSKeyedArchiver(requiringSecureCoding: false)
    r.record("a_equals_b", a == b)
    r.record("a_equals_a", a == a)
    r.record("hash_stable", a.hashValue == a.hashValue)
}
