// SPDX-License-Identifier: Apache-2.0
// O1: a root NSMutableArray holding one NSMutableString twice: whether the two decoded elements
// are === and NSMutableString.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_o1_shared_string_identity(_ r: Recorder) {
    let shared = NSMutableString(string: "twice")
    let root = NSMutableArray(array: [shared, shared])
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    let decoded = (try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, NSString.self] as [AnyClass], from: data)) as? NSArray
    r.record("count", decoded?.count)
    if let decoded = decoded, decoded.count == 2 {
        let first = decoded[0] as AnyObject
        let second = decoded[1] as AnyObject
        r.record("identical", first === second)
        r.record("mutable", [first is NSMutableString, second is NSMutableString])
    }
}
