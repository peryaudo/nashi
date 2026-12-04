// SPDX-License-Identifier: Apache-2.0
// A7: encodedData read twice without finishEncoding(): whether the two reads are equal, and
// whether a later finishEncoding() changes the data.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a7_encodeddata_twice(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(Int(7), forKey: "n")
    archiver.encode(NSString(string: "s"), forKey: "o")
    let first = archiver.encodedData
    let second = archiver.encodedData
    r.record("first_equals_second", first == second)
    archiver.finishEncoding()
    let third = archiver.encodedData
    r.record("after_finish_equals_first", third == first)
    r.record("first_length_positive", first.count > 0)
}
