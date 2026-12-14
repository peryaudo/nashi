// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y15_secure_mutable_ordered_set(_ r: Recorder) {
    let object = NSMutableOrderedSet(array: ["second", "first"])
    let data: Data
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        r.record("wrote", true)
    } catch {
        let failure = error as NSError
        r.record("write_error", ["domain": failure.domain, "code": failure.code] as [String: Any])
        return
    }

    let allowed: [AnyClass] = [NSMutableOrderedSet.self, NSOrderedSet.self, NSString.self]
    do {
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data)
        r.record("decoded", decoded != nil)
        r.record("is_mutable_ordered_set", decoded is NSMutableOrderedSet)
        if let set = decoded as? NSOrderedSet {
            r.record("members", (0..<set.count).map { set.object(at: $0) as? String })
        }
    } catch {
        let failure = error as NSError
        r.record("read_error", ["domain": failure.domain, "code": failure.code] as [String: Any])
    }
}
