// SPDX-License-Identifier: Apache-2.0
// S4: decodeObject(of: [NSNumber.self], forKey:) of a key holding an NSString on an unarchiver
// from init(forReadingWith:): the object unchecked, or nil.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

func probe_Foundation_NSCoding_s4_unchecked_classes_form(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(NSString(string: "text"), forKey: "s") }
    let u = NSKeyedUnarchiver(forReadingWith: data)
    r.record("requires_secure_coding", u.requiresSecureCoding)

    let value = u.decodeObject(of: [NSNumber.self], forKey: "s")
    r.record("value_string", (value as? NSString).map { $0 as String })
    r.record("value_is_nil", value == nil)
}
