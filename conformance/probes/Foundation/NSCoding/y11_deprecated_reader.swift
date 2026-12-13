// SPDX-License-Identifier: Apache-2.0
// Y11: systemVersion of a reader from the deprecated init(forReadingWith:) before and after the first decode.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y11_deprecated_reader(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: "s" as NSString, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    let u = NSKeyedUnarchiver(forReadingWith: data)
    r.record("before", Int(u.systemVersion))
    let v = u.decodeObject(of: NSString.self, forKey: NSKeyedArchiveRootObjectKey)
    r.record("decoded", v as String?)
    r.record("after", Int(u.systemVersion))
}
