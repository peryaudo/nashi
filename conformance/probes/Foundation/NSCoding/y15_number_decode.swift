// SPDX-License-Identifier: Apache-2.0
// Y15: an application subclass of NSNumber, archived under a fixed name and decoded with setClass and a class list holding the subclass.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
final class NSC_y15_number_Sub: NSNumber {}

func probe_Foundation_NSCoding_y15_number_decode(_ r: Recorder) {
    let o = NSC_y15_number_Sub(value: 42)
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y15.number.Sub", for: type(of: o))
    archiver.encode(o, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.setClass(type(of: o), forClassName: "probe.y15.number.Sub")
    let v = u.decodeObject(of: [type(of: o), NSString.self, NSNumber.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("result_is_nil", v == nil)
    r.record("is_subclass", v is NSC_y15_number_Sub)
    r.record("error", errorInfo(u.error))
    if let v = v {
        r.record("fields", ["is_number": v is NSNumber, "int_value": (v as? NSNumber)?.intValue ?? -1, "objc_type": (v as? NSNumber).map { String(cString: $0.objCType) } ?? "<none>"] as [String: Any])
    }
}
