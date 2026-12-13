// SPDX-License-Identifier: Apache-2.0
// Y17: an application subclass of NSMutableArray, archived under a fixed name and read back with setClass.
import Foundation
import ProbeKit


private func NSCy17_array_decode_with_base_errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func NSCy17_array_decode_with_base_describe(_ v: Any) -> Any {
    if let s = v as? String { return s }
    if let d = v as? Data { return ["data": [UInt8](d).map { Int($0) }] }
    if let d = v as? [String: Any] {
        var out: [String: Any] = [:]
        for (k, x) in d { out[k] = NSCy17_array_decode_with_base_describe(x) }
        return ["dict": out]
    }
    if let a = v as? [Any] { return a.map { NSCy17_array_decode_with_base_describe($0) } }
    if let n = v as? NSNumber { return n.doubleValue }
    return "<ref>"
}

private func NSCy17_array_decode_with_base_record(_ r: Recorder, _ data: Data) {
    var format = PropertyListSerialization.PropertyListFormat.xml
    guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format) as? [String: Any] else {
        r.record("read", false)
        return
    }
    r.record("read", true)
    r.record("top_keys", top.keys.sorted())
    let objects = (top["$objects"] as? [Any]) ?? []
    r.record("objects_count", objects.count)
    r.record("objects", objects.map { NSCy17_array_decode_with_base_describe($0) })
    r.record("top", NSCy17_array_decode_with_base_describe(top["$top"] ?? "<nil>"))
}

final class NSCy17_array_decode_with_base_Sub: NSMutableArray {
    var items: [Any] = []
    override var count: Int { items.count }
    override func object(at index: Int) -> Any { items[index] }
    override func insert(_ anObject: Any, at index: Int) { items.insert(anObject, at: index) }
    override func removeObject(at index: Int) { items.remove(at: index) }
    override func add(_ anObject: Any) { items.append(anObject) }
    override func removeLastObject() { items.removeLast() }
    override func replaceObject(at index: Int, with anObject: Any) { items[index] = anObject }
}

func probe_Foundation_NSCoding_y17_array_decode_with_base(_ r: Recorder) {
    let o = NSCy17_array_decode_with_base_Sub()
    o.items = [1, "a"]
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y17.array.Sub", for: type(of: o))
    archiver.encode(o, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.setClass(type(of: o), forClassName: "probe.y17.array.Sub")
    let v = u.decodeObject(of: [type(of: o), NSMutableArray.self, NSString.self, NSNumber.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("result_is_nil", v == nil)
    r.record("is_subclass", v is NSCy17_array_decode_with_base_Sub)
    r.record("is_mutable", v is NSMutableArray)
    r.record("error", NSCy17_array_decode_with_base_errorInfo(u.error))
    if let v = v {
        let a = v as? NSArray
        var elements: [String] = []
        for e in (a.map { $0 as [AnyObject] } ?? []) {
            if let s = e as? NSString { elements.append(s as String) }
            else if let n = e as? NSNumber { elements.append("n" + String(n.intValue)) }
            else { elements.append("<other>") }
        }
        var fields: [String: Any] = [:]
        fields["is_array"] = v is NSArray
        fields["count"] = a?.count ?? -1
        fields["elements"] = elements
        r.record("fields", fields)
    }
}
