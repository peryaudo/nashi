// SPDX-License-Identifier: Apache-2.0
// N7: as the public probe n7_string_to_number, with the root NSString "xyz" and the classes
// [NSNumber.self, NSString.self]: setClass(NSNumber.self, forClassName: "NSString") on an
// unarchiver, then decodeObject(of:forKey: "root").
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_n7_string_to_number_other(_ r: Recorder) {
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSString(string: "xyz"), requiringSecureCoding: true)) ?? Data()
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    u.setClass(NSNumber.self, forClassName: "NSString")
    let object = u.decodeObject(of: [NSNumber.self, NSString.self], forKey: "root")
    r.record("is_nil", object == nil)
    r.record("is_string", object is NSString)
    r.record("is_number", object is NSNumber)
    r.record("error", errorInfo(u.error))
}
