// SPDX-License-Identifier: Apache-2.0
// S6: as the public probe s6_set_secure, on an archive of one string: requiresSecureCoding set
// from false to true on an unarchiver from init(forReadingWith:), read back.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

func probe_Foundation_NSCoding_s6_set_secure_other(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(NSString(string: "s"), forKey: "x") }
    let u = NSKeyedUnarchiver(forReadingWith: data)
    let before = u.requiresSecureCoding
    u.requiresSecureCoding = true
    r.record("before", before)
    r.record("after", u.requiresSecureCoding)
}
