// SPDX-License-Identifier: Apache-2.0
// R6: the archive fields of a secure NSKeyedArchiver archive of immutable single.
import Foundation
import ProbeKit

private func IXK_r6_archive_single_immutable_hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d { s.append(digits[Int(b >> 4)]); s.append(digits[Int(b & 15)]) }
    return s
}
private func IXK_r6_archive_single_immutable_hexBytes(_ p: UnsafeRawPointer?, _ n: Int) -> String {
    guard let p = p, n > 0 else { return "" }
    return IXK_r6_archive_single_immutable_hex(Data(bytes: p, count: n))
}
private func IXK_r6_archive_single_immutable_pack(_ ranges: [(Int, Int)]) -> Data {
    var out = Data()
    func put(_ v: Int) {
        var u = UInt(bitPattern: v)
        while u >= 0x80 { out.append(UInt8(u & 0x7f) | 0x80); u >>= 7 }
        out.append(UInt8(u))
    }
    for (l, n) in ranges { put(l); put(n) }
    return out
}
private func IXK_r6_archive_single_immutable_ranges(_ s: NSIndexSet) -> [[Int]] {
    var o: [[Int]] = []
    s.enumerateRanges { rg, _ in o.append([rg.location, rg.length]) }
    return o
}
private func IXK_r6_archive_single_immutable_build(_ ranges: [(Int, Int)]) -> NSMutableIndexSet {
    let m = NSMutableIndexSet()
    for (l, n) in ranges { m.add(in: NSRange(location: l, length: n)) }
    return m
}

private func IXK_r6_archive_single_immutable_kind(_ v: Any) -> String {
    if let d = v as? Data { return "data:" + IXK_r6_archive_single_immutable_hex(d) }
    if let s = v as? String { return "string:" + s }
    if let n = v as? NSNumber { return "int:" + n.stringValue }
    return "other"
}
private func IXK_r6_archive_single_immutable_summary(_ data: Data) -> [String: Any] {
    var format = PropertyListSerialization.PropertyListFormat.xml
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format),
          let top = plist as? [String: Any], let objects = top["$objects"] as? [Any] else {
        return ["readable": false]
    }
    var dicts: [[String: Any]] = []
    var datas: [String] = []
    var classnames: [[String]] = []
    for o in objects {
        if let d = o as? Data { datas.append(IXK_r6_archive_single_immutable_hex(d)) }
        if let d = o as? [String: Any] {
            if d["$class"] != nil {
                var kinds: [String: String] = [:]
                for (k, v) in d where k != "$class" { kinds[k] = IXK_r6_archive_single_immutable_kind(v) }
                dicts.append(["keys": d.keys.sorted(), "kinds": kinds])
            }
            var names: [String] = []
            if let n = d["$classname"] as? String { names.append(n) }
            if let c = d["$classes"] as? [String] { names += c }
            if !names.isEmpty { classnames.append(names) }
        }
    }
    return ["readable": true, "objects_count": objects.count, "dicts": dicts, "data_elements": datas, "classnames": classnames]
}
func probe_Foundation_NSIndexSet_r6_archive_single_immutable(_ r: Recorder) {
    let set: NSIndexSet = NSIndexSet(indexSet: IXK_r6_archive_single_immutable_build([(128, 129)]) as NSIndexSet as IndexSet)
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    r.record("archived", true)
    r.record("archive", IXK_r6_archive_single_immutable_summary(data))
}
