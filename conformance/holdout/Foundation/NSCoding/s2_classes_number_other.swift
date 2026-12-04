// SPDX-License-Identifier: Apache-2.0
// S2: as the public probe s2_classes_number, with an NSString under the key and the classes
// [NSNumber.self, NSString.self].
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
final class NSC_s2_classes_number_other_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let value = coder.decodeObject(of: [NSNumber.self, NSString.self], forKey: "v")
        NSC_s2_classes_number_other_Holder.log["string"] = (value as? NSString).map { $0 as String } as Any
        NSC_s2_classes_number_other_Holder.log["error"] = errorText(coder.error)
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "seven"), forKey: "v")
    }
}

func probe_Foundation_NSCoding_s2_classes_number_other(_ r: Recorder) {
    NSC_s2_classes_number_other_Holder.log = [:]
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_s2_classes_number_other_Holder(), requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_s2_classes_number_other_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s2_classes_number_other_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s2_classes_number_other_Holder.log)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s2_classes_number_other_Holder.log = [:]
}
