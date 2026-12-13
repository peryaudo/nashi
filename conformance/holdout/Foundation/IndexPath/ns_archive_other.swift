// SPDX-License-Identifier: Apache-2.0
// archive and unarchive of other paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_archive_other(_ r: Recorder) {
    let o = NSIndexPath(indexes: [7, 0, 4, 9], length: 4)
    let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexPath.self, from: data)!
    r.record("equal", back == o)
    r.record("length", back.length)
    r.record("indexes", Array(back as IndexPath))
}
