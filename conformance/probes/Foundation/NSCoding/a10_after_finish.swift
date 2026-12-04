// SPDX-License-Identifier: Apache-2.0
// A10: systemVersion of the archiver of A4 after finishEncoding(), and whether encodedData read
// again equals the first read.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a10_after_finish(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(Int(7), forKey: "n")
    archiver.encode(NSString(string: "s"), forKey: "o")
    archiver.finishEncoding()
    let data = archiver.encodedData

    r.record("system_version", archiver.systemVersion)
    r.record("reread_equal", archiver.encodedData == data)
}
