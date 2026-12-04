// SPDX-License-Identifier: Apache-2.0
// S4: as the public probe s4_unchecked_type_form, decodeObject(of: NSDate.self, forKey:) of a
// key holding the NSString "word" on an unarchiver from init(forReadingWith:): nil or not.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

func probe_Foundation_NSCoding_s4_unchecked_type_form_other(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(NSString(string: "word"), forKey: "s") }
    let u = NSKeyedUnarchiver(forReadingWith: data)
    r.record("requires_secure_coding", u.requiresSecureCoding)

    let value = u.decodeObject(of: NSDate.self, forKey: "s")
    r.record("value_is_nil", value == nil)
}
