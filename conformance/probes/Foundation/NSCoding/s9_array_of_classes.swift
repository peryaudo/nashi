// SPDX-License-Identifier: Apache-2.0
// S9: decodeArrayOfObjects(ofClasses: [NSString.self, NSNumber.self], forKey:) inside init(coder:)
// of a key holding ["a", 1].
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func errorText(_ error: (any Error)?) -> [String: Any] {
    guard let error = error else { return ["none": true] }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
final class NSC_s9_array_of_classes_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let array = coder.decodeArrayOfObjects(ofClasses: [NSString.self, NSNumber.self], forKey: "a")
        NSC_s9_array_of_classes_Holder.log["array"] = (array?.map { element -> String in
            if let s = element as? NSString { return "string " + (s as String) }
            if let n = element as? NSNumber { return "number \(n.intValue)" }
            return "other"
        }) as Any
        NSC_s9_array_of_classes_Holder.log["error"] = errorText(coder.error)
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSArray(array: [NSString(string: "a"), NSNumber(value: 1)]), forKey: "a")
    }
}

func probe_Foundation_NSCoding_s9_array_of_classes(_ r: Recorder) {
    NSC_s9_array_of_classes_Holder.log = [:]
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_s9_array_of_classes_Holder(), requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_s9_array_of_classes_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s9_array_of_classes_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s9_array_of_classes_Holder.log)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s9_array_of_classes_Holder.log = [:]
}
