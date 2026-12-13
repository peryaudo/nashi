// SPDX-License-Identifier: Apache-2.0
// Y15: an application subclass of NSDictionary, archived under a fixed name and decoded with setClass and a class list holding the subclass.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
final class NSC_y15_dictionary_Sub: NSDictionary {
    var items: [String: Any] = [:]
    override var count: Int { items.count }
    override func object(forKey aKey: Any) -> Any? { (aKey as? String).flatMap { items[$0] } }
    override func keyEnumerator() -> NSEnumerator { (items.keys.sorted() as NSArray).objectEnumerator() }
}

func probe_Foundation_NSCoding_y15_dictionary_decode(_ r: Recorder) {
    let o = NSC_y15_dictionary_Sub()
    o.items = ["k": 1]
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y15.dictionary.Sub", for: type(of: o))
    archiver.encode(o, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.setClass(type(of: o), forClassName: "probe.y15.dictionary.Sub")
    let v = u.decodeObject(of: [type(of: o), NSString.self, NSNumber.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("result_is_nil", v == nil)
    r.record("is_subclass", v is NSC_y15_dictionary_Sub)
    r.record("error", errorInfo(u.error))
    if let v = v {
        r.record("fields", ["is_dictionary": v is NSDictionary, "count": (v as? NSDictionary)?.count ?? -1, "k": ((v as? NSDictionary)?["k"] as? NSNumber)?.intValue ?? -1] as [String: Any])
    }
}
