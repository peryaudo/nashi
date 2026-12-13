// SPDX-License-Identifier: Apache-2.0
// Y15: an application subclass of NSError, archived under a fixed name and decoded with setClass and a class list holding the subclass.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
final class NSC_y15_error_Sub: NSError {}

func probe_Foundation_NSCoding_y15_error_decode(_ r: Recorder) {
    let o = NSC_y15_error_Sub(domain: "probe.y15", code: 5, userInfo: nil)
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y15.error.Sub", for: type(of: o))
    archiver.encode(o, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.setClass(type(of: o), forClassName: "probe.y15.error.Sub")
    let v = u.decodeObject(of: [type(of: o), NSString.self, NSNumber.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("result_is_nil", v == nil)
    r.record("is_subclass", v is NSC_y15_error_Sub)
    r.record("error", errorInfo(u.error))
    if let v = v {
        r.record("fields", ["is_error": v is NSError, "domain": (v as? NSError)?.domain ?? "<none>", "code": (v as? NSError)?.code ?? -1] as [String: Any])
    }
}
