// SPDX-License-Identifier: Apache-2.0
// O5: an array root holding an NSString and an object whose init(coder:) returns nil: one element
// fewer, NSNull, or a failure.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_o5_failing_element_Fails: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        guard coder.containsValue(forKey: "must") else { return nil }
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(1), forKey: "other")
    }
}

func probe_Foundation_NSCoding_o5_failing_element(_ r: Recorder) {
    let failing = NSC_o5_failing_element_Fails()
    let root = NSArray(array: [NSString(string: "kept"), failing])
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, NSString.self, NSC_o5_failing_element_Fails.self] as [AnyClass], from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    let array = result as? NSArray
    r.record("count", array?.count)
    r.record("kinds", array.map { $0.map { element -> String in
        if element is NSString { return "string" }
        if element is NSNull { return "null" }
        if element is NSC_o5_failing_element_Fails { return "fails" }
        return "other"
    } })
}
