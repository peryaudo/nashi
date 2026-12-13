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
        var keys = Set<String>()
        var classNames = Set<String>()
        for o in (root?["$objects"] as? [Any]) ?? [] {
            if let d = o as? [String: Any] {
                if let n = d["$classname"] as? String { classNames.insert(n) }
                else { for k in d.keys { keys.insert(k) } }
            }
        }
        r.record("classNames", classNames.sorted())
        r.record("objectKeys", keys.sorted())
    } catch {
        r.record("threw", true)
    }
}
