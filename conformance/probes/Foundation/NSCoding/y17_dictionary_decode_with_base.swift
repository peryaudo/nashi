// SPDX-License-Identifier: Apache-2.0
// Y17: an application subclass of NSMutableDictionary, archived under a fixed name and read back with setClass.
import Foundation
import ProbeKit


private func NSCy17_dictionary_decode_with_base_errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func NSCy17_dictionary_decode_with_base_describe(_ v: Any) -> Any {
    if let s = v as? String { return s }
    if let d = v as? Data { return ["data": [UInt8](d).map { Int($0) }] }
    if let d = v as? [String: Any] {
        var out: [String: Any] = [:]
        for (k, x) in d { out[k] = NSCy17_dictionary_decode_with_base_describe(x) }
        return ["dict": out]
    }
    if let a = v as? [Any] { return a.map { NSCy17_dictionary_decode_with_base_describe($0) } }
    if let n = v as? NSNumber { return n.doubleValue }
    return "<ref>"
}

private func NSCy17_dictionary_decode_with_base_record(_ r: Recorder, _ data: Data) {
    var format = PropertyListSerialization.PropertyListFormat.xml
    guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format) as? [String: Any] else {
        r.record("read", false)
        return
    }
    r.record("read", true)
    r.record("top_keys", top.keys.sorted())
    let objects = (top["$objects"] as? [Any]) ?? []
    r.record("objects_count", objects.count)
    r.record("objects", objects.map { NSCy17_dictionary_decode_with_base_describe($0) })
    r.record("top", NSCy17_dictionary_decode_with_base_describe(top["$top"] ?? "<nil>"))
}

final class NSCy17_dictionary_decode_with_base_Sub: NSMutableDictionary {
    var store: [String: Any] = [:]
    override var count: Int { store.count }
    override func object(forKey aKey: Any) -> Any? { (aKey as? String).flatMap { store[$0] } }
    override func keyEnumerator() -> NSEnumerator { (store.keys.sorted() as NSArray).objectEnumerator() }
    override func setObject(_ anObject: Any, forKey aKey: any NSCopying) { if let k = aKey as? String { store[k] = anObject } }
    override func removeObject(forKey aKey: Any) { if let k = aKey as? String { store[k] = nil } }
}

func probe_Foundation_NSCoding_y17_dictionary_decode_with_base(_ r: Recorder) {
    let o = NSCy17_dictionary_decode_with_base_Sub()
    o.store = ["k": 1]
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y17.dict.Sub", for: type(of: o))
    archiver.encode(o, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.setClass(type(of: o), forClassName: "probe.y17.dict.Sub")
    let v = u.decodeObject(of: [type(of: o), NSMutableDictionary.self, NSString.self, NSNumber.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("result_is_nil", v == nil)
    r.record("is_subclass", v is NSCy17_dictionary_decode_with_base_Sub)
    r.record("is_mutable", v is NSMutableDictionary)
    r.record("error", NSCy17_dictionary_decode_with_base_errorInfo(u.error))
    if let v = v {
        let d = v as? NSDictionary
        var entries: [String] = []
        for k in (d?.allKeys ?? []) { entries.append("\(k)=\(d?[k] ?? "nil")") }
        r.record("fields", ["is_dictionary": v is NSDictionary, "count": d?.count ?? -1, "entries": entries.sorted()] as [String: Any])
    }
}
