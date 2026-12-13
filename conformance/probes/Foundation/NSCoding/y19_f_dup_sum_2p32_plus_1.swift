// SPDX-License-Identifier: Apache-2.0
// Y19: one member named twice with multiplicities 2^31 and 2^31 + 1 (total 2^32 + 1).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y19_f_dup_sum_2p32_plus_1(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(NSCountedSet(array: ["a"]), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    var format = PropertyListSerialization.PropertyListFormat.xml
    guard let plist = (try? PropertyListSerialization.propertyList(from: archiver.encodedData, options: [.mutableContainers], format: &format)) as? NSMutableDictionary,
          let objects = plist["$objects"] as? NSMutableArray else {
        r.record("read", false)
        return
    }
    var applied = false
    for case let entry as NSMutableDictionary in objects {
        if entry["NS.count"] != nil, entry["NS.object0"] != nil, entry["NS.count0"] != nil {
            entry["NS.count"] = NSNumber(value: 2)
            entry["NS.object1"] = entry["NS.object0"]
            entry["NS.count0"] = NSNumber(value: Int64(2147483648))
            entry["NS.count1"] = NSNumber(value: Int64(2147483649))
            applied = true
        }
    }
    r.record("edit_applied", applied)
    guard let edited = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else {
        r.record("serialized", false)
        return
    }
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSSet.self, NSCountedSet.self, NSString.self, NSNumber.self], from: edited)
    } catch {
        caught = error
    }
    r.record("threw", caught != nil)
    if let ns = caught as NSError? {
        r.record("error", ["domain": ns.domain, "code": ns.code, "localized": ns.localizedDescription] as [String: Any])
    }
    guard let value = result else {
        r.record("result_is_nil", true)
        return
    }
    var fields: [String: Any] = [:]
    if let c = value as? NSCountedSet {
        fields["distinct"] = c.count
        fields["count_a"] = String(c.count(for: "a"))
    } else {
        fields["other"] = true
    }
    r.record("result", fields)
}
