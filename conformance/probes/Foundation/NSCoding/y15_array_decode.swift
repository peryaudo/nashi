// SPDX-License-Identifier: Apache-2.0
// Y15: an application subclass of NSArray, archived under a fixed name and decoded with setClass and a class list holding the subclass.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
private func elementText(_ o: AnyObject) -> String {
    if let s = o as? NSString { return s as String }
    if let n = o as? NSNumber { return "n\(n.intValue)" }
    return "<other>"
}

final class NSC_y15_array_Sub: NSArray {
    var items: [Any] = []
    override var count: Int { items.count }
    override func object(at index: Int) -> Any { items[index] }
}

func probe_Foundation_NSCoding_y15_array_decode(_ r: Recorder) {
    let o = NSC_y15_array_Sub()
    o.items = ["a", 1]
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y15.array.Sub", for: type(of: o))
    archiver.encode(o, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.setClass(type(of: o), forClassName: "probe.y15.array.Sub")
    let v = u.decodeObject(of: [type(of: o), NSString.self, NSNumber.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("result_is_nil", v == nil)
    r.record("is_subclass", v is NSC_y15_array_Sub)
    r.record("error", errorInfo(u.error))
    if let v = v {
        r.record("fields", ["is_array": v is NSArray, "count": (v as? NSArray)?.count ?? -1, "elements": ((v as? NSArray).map { $0 as [AnyObject] } ?? []).map { elementText($0) }] as [String: Any])
    }
}
