// SPDX-License-Identifier: Apache-2.0
// top-level subclass archive, other indexes.
import Foundation
import ProbeKit

final class HoldIPSub: NSIndexPath, @unchecked Sendable {}

func probe_Foundation_IndexPath_ns_subclass_archive_other(_ r: Recorder) {
    let o = HoldIPSub(indexes: [4, 8, 15], length: 3)
    let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: false)
    do {
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSIndexPath.self, HoldIPSub.self], from: data)
        r.record("decoded", back != nil)
        r.record("sameClass", back.map { type(of: $0) == HoldIPSub.self })
        r.record("indexes", (back as? NSIndexPath).map { Array($0 as IndexPath) })
    } catch {
        r.record("decoded", false)
        r.record("errorCode", (error as NSError).code)
    }
}
