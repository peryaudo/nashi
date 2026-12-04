// SPDX-License-Identifier: Apache-2.0
// S9: decodeDictionary(withKeysOfClasses: [NSString.self], objectsOfClasses: [NSString.self,
// NSNumber.self], forKey:) inside init(coder:) of ["a": 1, "b": "c"].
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
final class NSC_s9_dictionary_classes_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let dictionary = coder.decodeDictionary(withKeysOfClasses: [NSString.self], objectsOfClasses: [NSString.self, NSNumber.self], forKey: "d")
        var described: [String: String] = [:]
        for (key, value) in dictionary ?? [:] {
            let text = (key.base as? String) ?? "other key"
            if let s = value as? NSString { described[text] = "string " + (s as String) }
            else if let n = value as? NSNumber { described[text] = "number \(n.intValue)" }
            else { described[text] = "other" }
        }
        NSC_s9_dictionary_classes_Holder.log["is_nil"] = dictionary == nil
        NSC_s9_dictionary_classes_Holder.log["entries"] = described
        NSC_s9_dictionary_classes_Holder.log["error"] = errorText(coder.error)
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSDictionary(dictionary: ["a": 1, "b": "c"]), forKey: "d")
    }
}

func probe_Foundation_NSCoding_s9_dictionary_classes(_ r: Recorder) {
    NSC_s9_dictionary_classes_Holder.log = [:]
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_s9_dictionary_classes_Holder(), requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_s9_dictionary_classes_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s9_dictionary_classes_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s9_dictionary_classes_Holder.log)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s9_dictionary_classes_Holder.log = [:]
}
