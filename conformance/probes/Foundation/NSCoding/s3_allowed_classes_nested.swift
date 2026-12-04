// SPDX-License-Identifier: Apache-2.0
// S3: allowedClasses read inside init(coder:) of a class that is the value read by
// decodeObject(of: [Inner.self, NSString.self], forKey:).
import Foundation
import ProbeKit

final class NSC_s3_allowed_classes_nested_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let allowed = coder.allowedClasses
        NSC_s3_allowed_classes_nested_Holder.log["outer"] = [
            "is_nil": allowed == nil,
            "count": (allowed?.count) as Any,
            "has_nsstring": (allowed?.contains { ($0.base as? AnyClass).map { ObjectIdentifier($0) == ObjectIdentifier(NSString.self) } ?? false }) as Any,
        ]
        let inner = coder.decodeObject(of: [NSC_s3_allowed_classes_nested_Inner.self, NSString.self], forKey: "inner")
        NSC_s3_allowed_classes_nested_Holder.log["inner_decoded"] = inner is NSC_s3_allowed_classes_nested_Inner
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSC_s3_allowed_classes_nested_Inner(), forKey: "inner")
    }
}

final class NSC_s3_allowed_classes_nested_Inner: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let allowed = coder.allowedClasses
        NSC_s3_allowed_classes_nested_Holder.log["inner"] = [
            "is_nil": allowed == nil,
            "count": (allowed?.count) as Any,
            "has_nsstring": (allowed?.contains { ($0.base as? AnyClass).map { ObjectIdentifier($0) == ObjectIdentifier(NSString.self) } ?? false }) as Any,
        ]
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(2), forKey: "w")
    }
}

func probe_Foundation_NSCoding_s3_allowed_classes_nested(_ r: Recorder) {
    NSC_s3_allowed_classes_nested_Holder.log = [:]
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_s3_allowed_classes_nested_Holder(), requiringSecureCoding: true)) ?? Data()
    let result = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s3_allowed_classes_nested_Holder.self, from: data)
    r.record("decoded", result != nil)
    r.record("inside_init", NSC_s3_allowed_classes_nested_Holder.log)
    NSC_s3_allowed_classes_nested_Holder.log = [:]
}
