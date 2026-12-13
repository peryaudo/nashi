// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_fields_cachePolicy(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    m.cachePolicy = .returnCacheDataDontLoad
    func describe(_ v: Any, _ objs: [Any]) -> String {
        if let d = v as? [String: Any], let uid = d["CF$UID"] as? Int, uid < objs.count {
            let t = objs[uid]
            if let td = t as? [String: Any] {
                if let c = td["$class"] as? [String: Any], let ci = c["CF$UID"] as? Int,
                   let cd = objs[ci] as? [String: Any] {
                    return "object:" + ((cd["$classname"] as? String) ?? "?") + ":" + td.keys.filter { $0 != "$class" }.sorted().joined(separator: ",")
                }
                return "dict"
            }
            if let s = t as? String { return "string:" + s }
            if let b = t as? Bool { return "bool:\(b)" }
            if let n = t as? NSNumber { return "number:\(n)" }
            if let dt = t as? Data { return "data:\(dt.count)" }
            return "other"
        }
        if let b = v as? Bool { return "bool:\(b)" }
        if let n = v as? NSNumber { return "number:\(n)" }
        if let s = v as? String { return "string:" + s }
        if let dt = v as? Data { return "data:\(dt.count)" }
        return "other"
    }
    for secure in [false, true] {
        let tag = secure ? "secure" : "plain"
        let a = NSKeyedArchiver(requiringSecureCoding: secure)
        a.outputFormat = .xml
        a.encode(m, forKey: "root")
        a.finishEncoding()
        guard let plist = try? PropertyListSerialization.propertyList(from: a.encodedData, options: [], format: nil),
              let root = plist as? [String: Any],
              let objs = root["$objects"] as? [Any],
              let top = root["$top"] as? [String: Any],
              let ruid = (top["root"] as? [String: Any])?["CF$UID"] as? Int,
              let rd = objs[ruid] as? [String: Any] else {
            r.record(tag + "_parsed", false)
            continue
        }
        for k in rd.keys.sorted() where k != "$class" {
            r.record(tag + "_" + k, describe(rd[k]!, objs))
        }
    }
}
