// SPDX-License-Identifier: Apache-2.0
// O1: as the public probe o1_shared_string_identity, with one NSMutableString three times beside
// another.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_o1_shared_string_identity_other(_ r: Recorder) {
    let shared = NSMutableString(string: "thrice")
    let other = NSMutableString(string: "once")
    let root = NSMutableArray(array: [shared, other, shared, shared])
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    let decoded = (try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, NSString.self] as [AnyClass], from: data)) as? NSArray
    r.record("count", decoded?.count)
    if let decoded = decoded, decoded.count == 4 {
        let objects = (0..<4).map { decoded[$0] as AnyObject }
        r.record("identical_0_2_3", objects[0] === objects[2] && objects[2] === objects[3])
        r.record("identical_0_1", objects[0] === objects[1])
        r.record("mutable", objects.map { $0 is NSMutableString })
    }
}
