// SPDX-License-Identifier: Apache-2.0
// S9: decodeArrayOfObjects(ofClass: NSString.self, forKey:) and decodeDictionary(withKeyClass:
// NSString.self, objectClass: NSNumber.self, forKey:) inside init(coder:).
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
final class NSC_s9_array_dictionary_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let array = coder.decodeArrayOfObjects(ofClass: NSString.self, forKey: "a")
        let dictionary = coder.decodeDictionary(withKeyClass: NSString.self, objectClass: NSNumber.self, forKey: "d")
        NSC_s9_array_dictionary_Holder.log["array"] = (array?.map { $0 as String }) as Any
        NSC_s9_array_dictionary_Holder.log["dictionary_x"] = (dictionary?[NSString(string: "x")]?.intValue) as Any
        NSC_s9_array_dictionary_Holder.log["error"] = errorText(coder.error)
    }
    func encode(with coder: NSCoder) {
        coder.encode(["a", "b"] as NSArray, forKey: "a")
        coder.encode(["x": 1] as NSDictionary, forKey: "d")
    }
}

func probe_Foundation_NSCoding_s9_array_dictionary(_ r: Recorder) {
    NSC_s9_array_dictionary_Holder.log = [:]
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_s9_array_dictionary_Holder(), requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_s9_array_dictionary_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s9_array_dictionary_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s9_array_dictionary_Holder.log)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s9_array_dictionary_Holder.log = [:]
}
