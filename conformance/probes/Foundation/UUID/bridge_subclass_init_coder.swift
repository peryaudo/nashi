// SPDX-License-Identifier: Apache-2.0
// A program's NSUUID subclass decoded through the inherited init(coder:) from an NSUUID archive.
import Foundation
import ProbeKit

private final class Sub: NSUUID {}

func probe_Foundation_UUID_bridge_subclass_init_coder(_ r: Recorder) {
    let o = NSUUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!
    let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
    let u = try! NSKeyedUnarchiver(forReadingFrom: data)
    u.requiresSecureCoding = false
    u.setClass(Sub.self, forClassName: "NSUUID")
    let back = u.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSUUID
    r.record("made", back != nil)
    r.record("isSub", back?.isMember(of: Sub.self))
    r.record("bytes", back.map { withUnsafeBytes(of: ($0 as UUID).uuid) { $0.map { Int($0) } } })
}
