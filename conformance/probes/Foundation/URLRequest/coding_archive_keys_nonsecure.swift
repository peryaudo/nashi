// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_keys_nonsecure(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    m.httpMethod = "PUT"
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: false)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        let root = plist as? [String: Any]
        let top = root?["$top"] as? [String: Any]
        r.record("topKeys", (top ?? [:]).keys.sorted())
        func uidOf(_ v: Any) -> Int? {
            if let d = v as? [String: Any], let n = d["CF$UID"] as? NSNumber { return n.intValue }
            let t = String(describing: v)
            if t.contains("UID"), let rg = t.range(of: "value = ") { return Int(t[rg.upperBound...].prefix { $0.isNumber }) }
            return nil
        }
        let objs = (root?["$objects"] as? [Any]) ?? []
        r.record("objectCount", objs.count)
        var byClass: [String: Set<String>] = [:]
        var classNames = Set<String>()
        for o in objs {
            guard let d = o as? [String: Any] else { continue }
            if let n = d["$classname"] as? String { classNames.insert(n); continue }
            guard let c = d["$class"], let ci = uidOf(c), ci < objs.count,
                  let cd = objs[ci] as? [String: Any], let n = cd["$classname"] as? String else { continue }
            byClass[n, default: []].formUnion(d.keys.filter { $0 != "$class" })
        }
        r.record("classNames", classNames.sorted())
        for n in byClass.keys.sorted() { r.record("keys_" + n, byClass[n]!.sorted()) }
    } catch {
        r.record("threw", true)
        r.record("threwDomain", (error as NSError).domain)
        r.record("threwCode", (error as NSError).code)
    }
}
