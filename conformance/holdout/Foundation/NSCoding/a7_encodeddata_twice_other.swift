// SPDX-License-Identifier: Apache-2.0
// A7: as the public probe a7_encodeddata_twice, with a Bool under "b" and a Double under "d".
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a7_encodeddata_twice_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(true, forKey: "b")
    archiver.encode(2.25, forKey: "d")
    let first = archiver.encodedData
    let second = archiver.encodedData
    r.record("first_equals_second", first == second)
    archiver.finishEncoding()
    let third = archiver.encodedData
    r.record("after_finish_equals_first", third == first)
    r.record("first_length_positive", first.count > 0)
}
