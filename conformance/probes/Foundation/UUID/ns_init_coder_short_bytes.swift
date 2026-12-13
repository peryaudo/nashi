// SPDX-License-Identifier: Apache-2.0
// init?(coder:) on an NSUUID archive holding 8 bytes instead of 16.
import Foundation
import ProbeKit

func probe_Foundation_UUID_ns_init_coder_short_bytes(_ r: Recorder) {
    let o = NSUUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!
    let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
    var plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil) as! [String: Any]
    var objects = plist["$objects"] as! [Any]
    for i in objects.indices {
        guard var d = objects[i] as? [String: Any], d["$classname"] == nil else { continue }
        for (k, v) in d { if let b = v as? Data { d[k] = b.prefix(8) as Data } }
        objects[i] = d
    }
    plist["$objects"] = objects
    let out = try! PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSUUID.self, from: out)
    r.record("result", back == nil ? "nil" : "object")
}
