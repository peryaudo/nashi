// SPDX-License-Identifier: Apache-2.0
// R4: unarchiving R1's archive without NSNumber among the classes: whether it throws, and the error.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r4_numbers_not_allowed(_ r: Recorder) {
    let s = NSSet(array: [str("a"), str("b"), num(1)])
    let data = archive(s)
    r.record("archived", data != nil)
    guard let data else { return }
    do {
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSSet.self, NSString.self], from: data)
        r.record("threw", false)
        r.record("is_nil", back == nil)
    } catch {
        r.record("threw", true)
        r.record("domain", (error as NSError).domain)
        r.record("code", (error as NSError).code)
    }
}
