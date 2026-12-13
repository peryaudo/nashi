// SPDX-License-Identifier: Apache-2.0
// unarchive the archives.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_unarchive_roundtrip(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 5), NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath(indexes: [1, 2, 3], length: 3), NSIndexPath(indexes: [-1, Int.max], length: 2)]
    var equal: [Bool] = []
    var names: [String] = []
    for o in objs {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
        let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexPath.self, from: data)!
        equal.append(back == o)
        names.append(NSStringFromClass(type(of: back)))
    }
    r.record("equal", equal)
    r.record("class", names)
}
