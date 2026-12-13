// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_init_explicit_defaults(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let plain = NSMutableURLRequest(url: u)
    let explicit = NSMutableURLRequest(url: u, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 60)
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
    func keys(_ m: NSMutableURLRequest) -> [String]? {
        let a = NSKeyedArchiver(requiringSecureCoding: true)
        a.outputFormat = .xml
        a.encode(m, forKey: "root")
        a.finishEncoding()
        guard let plist = try? PropertyListSerialization.propertyList(from: a.encodedData, options: [], format: nil),
              let root = plist as? [String: Any],
              let objs = root["$objects"] as? [Any],
              let top = root["$top"] as? [String: Any],
              let rv = top["root"], let ruid = uidOf(rv), ruid < objs.count,
              let rd = objs[ruid] as? [String: Any] else { return nil }
        return rd.keys.filter { $0 != "$class" }.sorted().map { $0 + "=" + describe(rd[$0]!, objs) }
    }
    let kp = keys(plain), ke = keys(explicit)
    r.record("plain", kp ?? [])
    r.record("explicit", ke ?? [])
    r.record("same", kp == ke)
}
