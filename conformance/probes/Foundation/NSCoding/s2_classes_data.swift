// SPDX-License-Identifier: Apache-2.0
// S2: decodeObject(of: [NSString.self, NSNumber.self], forKey:) of a key holding an NSData: nil or
// not, whether the value is an NSData, and its bytes.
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
final class NSC_s2_classes_data_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let value = coder.decodeObject(of: [NSString.self, NSNumber.self], forKey: "v")
        NSC_s2_classes_data_Holder.log["value_is_nil"] = value == nil
        NSC_s2_classes_data_Holder.log["is_data"] = value is NSData
        NSC_s2_classes_data_Holder.log["bytes"] = ((value as? NSData).map { Array($0 as Data).map { Int($0) } }) as Any
        NSC_s2_classes_data_Holder.log["error"] = errorText(coder.error)
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSData(data: Data([1, 2])), forKey: "v")
    }
}

func probe_Foundation_NSCoding_s2_classes_data(_ r: Recorder) {
    NSC_s2_classes_data_Holder.log = [:]
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_s2_classes_data_Holder(), requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_s2_classes_data_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s2_classes_data_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s2_classes_data_Holder.log)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s2_classes_data_Holder.log = [:]
}
