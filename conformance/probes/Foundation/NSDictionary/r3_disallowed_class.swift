// SPDX-License-Identifier: Apache-2.0
// R3: R1's archive unarchived with only NSDictionary and NSString allowed: nil or not, and the error.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSDictionary_r3_disallowed_class(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", str("x"))])
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: d, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    r.record("archived", true)
    do {
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSDictionary.self, NSString.self], from: data)
        r.record("threw", false)
        r.record("is_nil", back == nil)
    } catch {
        r.record("threw", true)
        r.record("error", errorInfo(error))
    }
}
