// SPDX-License-Identifier: Apache-2.0
// O1: unarchivedObject(ofClasses:from:) with a Set<AnyHashable> of classes, made from an NSSet, on
// the archive of a root NSMutableArray holding one NSMutableString twice.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_o1_classes_set_form(_ r: Recorder) {
    let shared = NSMutableString(string: "twice")
    let root = NSMutableArray(array: [shared, shared])
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    let classes = NSSet(array: [NSArray.self, NSString.self]) as? Set<AnyHashable>
    r.record("set_made", classes != nil)
    guard let classes = classes else { return }
    var threw = false
    var decoded: NSArray? = nil
    do {
        decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data) as? NSArray
    } catch {
        threw = true
    }
    r.record("threw", threw)
    r.record("count", decoded?.count)
    if let decoded = decoded, decoded.count == 2 {
        r.record("identical", (decoded[0] as AnyObject) === (decoded[1] as AnyObject))
    }
}
