// SPDX-License-Identifier: Apache-2.0
// A10: as the public probe a10_after_finish, with a string only under "t" and finishEncoding() called twice.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a10_after_finish_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSString(string: "t"), forKey: "t")
    archiver.finishEncoding()
    let data = archiver.encodedData
    archiver.finishEncoding()
    r.record("system_version", archiver.systemVersion)
    r.record("reread_equal", archiver.encodedData == data)
}
