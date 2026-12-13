// SPDX-License-Identifier: Apache-2.0
// Keys of the NSUUID object in a keyed archive.
import Foundation
import ProbeKit

private func bytes(_ u: UUID) -> [Int] { withUnsafeBytes(of: u.uuid) { $0.map { Int($0) } } }
private func nsBytes(_ o: NSUUID) -> [Int] {
    var b = [UInt8](repeating: 0, count: 16)
    b.withUnsafeMutableBufferPointer { o.getBytes($0.baseAddress!) }
    return b.map { Int($0) }
}
private let seq = UUID(uuid: (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15))
private let example = UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!

func probe_Foundation_UUID_ns_archive_keys(_ r: Recorder) {
    let o = seq as NSUUID
    let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil) as! [String: Any]
    let objects = plist["$objects"] as! [Any]
    var found = [[String: String]]()
    for item in objects {
        guard let d = item as? [String: Any], d["$classname"] == nil else { continue }
        var entry = [String: String]()
        for (k, v) in d {
            if let data = v as? Data { entry[k] = "Data:" + data.map { String($0) }.joined(separator: ",") }
            else if let s = v as? String { entry[k] = "String:" + s }
            else { entry[k] = "other" }
        }
        found.append(entry)
    }
    r.record("objects", found.map { $0.keys.sorted() })
    r.record("dataValues", found.flatMap { $0.values.filter { $0.hasPrefix("Data:") } })
}
