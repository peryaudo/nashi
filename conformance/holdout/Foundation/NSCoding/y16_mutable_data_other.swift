// SPDX-License-Identifier: Apache-2.0
// Y16: the object table of an NSMutableData of one byte, xml.
import Foundation
import ProbeKit


private func NSCy16_mutable_data_uid(_ v: Any) -> Int? {
    let s = String(describing: v)
    guard let range = s.range(of: "value = ") else { return nil }
    let digits = s[range.upperBound...].prefix { $0.isNumber }
    return Int(digits)
}

private func NSCy16_mutable_data_json(_ v: Any) -> String {
    guard JSONSerialization.isValidJSONObject(["v": v]),
          let d = try? JSONSerialization.data(withJSONObject: ["v": v], options: [.sortedKeys]) else { return "?" }
    return String(decoding: d, as: UTF8.self)
}

private func NSCy16_mutable_data_tree(_ objects: [Any], _ v: Any, _ depth: Int, sortList: Bool = false) -> Any {
    if let s = v as? String { return s }
    if let d = v as? Data { return ["data": [UInt8](d).map { Int($0) }] }
    if let d = v as? Date { return ["date": d.timeIntervalSinceReferenceDate] }
    if let d = v as? [String: Any] {
        var out: [String: Any] = [:]
        for (k, x) in d { out[k] = NSCy16_mutable_data_tree(objects, x, depth, sortList: k == "NS.objects") }
        return ["dict": out]
    }
    if let a = v as? [Any] {
        let items = a.map { NSCy16_mutable_data_tree(objects, $0, depth) }
        return sortList ? items.sorted { NSCy16_mutable_data_json($0) < NSCy16_mutable_data_json($1) } : items
    }
    if let n = v as? NSNumber { return n.doubleValue }
    if let i = NSCy16_mutable_data_uid(v), i >= 0, i < objects.count, depth < 6 {
        return ["ref": NSCy16_mutable_data_tree(objects, objects[i], depth + 1)]
    }
    return "<ref>"
}

private func NSCy16_mutable_data_record(_ r: Recorder, _ data: Data) {
    var format = PropertyListSerialization.PropertyListFormat.xml
    guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format) as? [String: Any] else {
        r.record("read", false)
        return
    }
    r.record("read", true)
    r.record("format_is_xml", format == .xml)
    r.record("top_keys", top.keys.sorted())
    r.record("archiver", top["$archiver"] as? String)
    r.record("version", (top["$version"] as? NSNumber)?.intValue)
    let objects = (top["$objects"] as? [Any]) ?? []
    r.record("objects_count", objects.count)
    r.record("top_dict_keys", ((top["$top"] as? [String: Any]) ?? [:]).keys.sorted())
    r.record("top", NSCy16_mutable_data_tree(objects, top["$top"] ?? "<nil>", 0))
}

func probe_Foundation_NSCoding_y16_mutable_data_other(_ r: Recorder) {
    let root: NSObject = NSMutableData(bytes: [UInt8]([9]), length: 1)
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .xml
    archiver.encode(root, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    NSCy16_mutable_data_record(r, archiver.encodedData)
}
