// SPDX-License-Identifier: Apache-2.0
// S3: as the public probe s3_allowed_classes_top, with a class that encodes a string:
// allowedClasses read inside init(coder:) of a class decoded by
// unarchivedObject(ofClass:from:).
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
final class NSC_s3_allowed_classes_top_other_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let allowed = coder.allowedClasses
        NSC_s3_allowed_classes_top_other_Holder.log["top"] = [
            "is_nil": allowed == nil,
            "count": (allowed?.count) as Any,
            "has_nsstring": (allowed?.contains { ($0.base as? AnyClass).map { ObjectIdentifier($0) == ObjectIdentifier(NSString.self) } ?? false }) as Any,
        ]
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "s"), forKey: "t")
    }
}

func probe_Foundation_NSCoding_s3_allowed_classes_top_other(_ r: Recorder) {
    NSC_s3_allowed_classes_top_other_Holder.log = [:]
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_s3_allowed_classes_top_other_Holder(), requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_s3_allowed_classes_top_other_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s3_allowed_classes_top_other_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s3_allowed_classes_top_other_Holder.log)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s3_allowed_classes_top_other_Holder.log = [:]
}
