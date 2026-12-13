// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_rearchive_decoded_pipelining_false(_ r: Recorder) {
    let src = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    src.httpShouldUsePipelining = false
    guard let blob = try? NSKeyedArchiver.archivedData(withRootObject: src, requiringSecureCoding: true),
          let m = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: blob) else {
        r.record("decoded", false)
        return
    }
    r.record("decoded_pipelining", m.httpShouldUsePipelining)
    func uidOf(_ v: Any) -> Int? {
        if let d = v as? [String: Any], let n = d["CF$UID"] as? NSNumber { return n.intValue }
        let s = String(describing: v)
        if s.contains("UID"), let rg = s.range(of: "value = ") {
            let tail = s[rg.upperBound...].prefix { $0.isNumber }
            return Int(tail)
        }
        return nil
    }
    func scalar(_ t: Any) -> String? {
        if let s = t as? String { return "string:" + s }
        if let dt = t as? Data { return "data:\(dt.count)" }
        if let n = t as? NSNumber { return "number:\(n)" }
        return nil
    }
    func describe(_ v: Any, _ objs: [Any], _ depth: Int = 0) -> String {
        guard let uid = uidOf(v), uid >= 0, uid < objs.count else { return scalar(v) ?? "other" }
        let t = objs[uid]
        if let td = t as? [String: Any] {
            var cname = "?"
            if let c = td["$class"], let ci = uidOf(c), ci < objs.count, let cd = objs[ci] as? [String: Any] {
                cname = (cd["$classname"] as? String) ?? "?"
            }
            if depth < 2, let ks = td["NS.keys"] as? [Any], let vs = td["NS.objects"] as? [Any] {
                var pairs: [String] = []
                for (k, x) in zip(ks, vs) { pairs.append(describe(k, objs, depth + 1) + "=" + describe(x, objs, depth + 1)) }
                return "object:" + cname + "{" + pairs.sorted().joined(separator: ";") + "}"
            }
            return "object:" + cname + ":" + td.keys.filter { $0 != "$class" }.sorted().joined(separator: ",")
        }
        return scalar(t) ?? "other"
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
              let rv = top["root"], let ruid = uidOf(rv), ruid < objs.count,
              let rd = objs[ruid] as? [String: Any] else {
            r.record(tag + "_parsed", false)
            r.record(tag + "_plistType", String(describing: type(of: try? PropertyListSerialization.propertyList(from: a.encodedData, options: [], format: nil))))
            continue
        }
        for k in rd.keys.sorted() where k != "$class" {
            r.record(tag + "_" + k, describe(rd[k]!, objs))
        }
        if let c = rd["$class"], let ci = uidOf(c), let cd = objs[ci] as? [String: Any] {
            r.record(tag + "_ownerClass", (cd["$classname"] as? String) ?? "?")
            r.record(tag + "_ownerKeys", rd.keys.filter { $0 != "$class" }.sorted())
        }
    }
}
