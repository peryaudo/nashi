// SPDX-License-Identifier: Apache-2.0
// Y19: a counted set whose multiplicity is 2^60 - 1, one below the smallest observed rejection.
import Foundation
import ProbeKit


private func NSCy19_g_counted_2p60_minus_1_errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code, "localized": ns.localizedDescription]
}

func probe_Foundation_NSCoding_y19_g_counted_2p60_minus_1(_ r: Recorder) {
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
            entry["NS.count0"] = NSNumber(value: 1_152_921_504_606_846_975)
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
        result = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSSet.self, NSCountedSet.self, NSDictionary.self, NSString.self, NSNumber.self], from: edited)
    } catch {
        caught = error
    }
    r.record("threw", caught != nil)
    r.record("error", NSCy19_g_counted_2p60_minus_1_errorInfo(caught))
    guard let value = result else {
        r.record("result_is_nil", true)
        return
    }
    var fields: [String: Any] = [:]
    if let s = value as? NSSet {
        fields["is_counted"] = value is NSCountedSet
        fields["count"] = s.count
        fields["members"] = s.allObjects.map { "\($0)" }.sorted()
        if let c = value as? NSCountedSet {
            var counts: [String: String] = [:]
            for m in c.allObjects { counts["\(m)"] = "\(c.count(for: m))" }
            fields["counts"] = counts
        }
    } else if let d = value as? NSDictionary {
        fields["is_dictionary"] = true
        fields["count"] = d.count
        fields["entries"] = d.allKeys.map { "\($0)=\(d[$0] ?? "nil")" }.sorted()
    } else {
        fields["other"] = true
    }
    r.record("result", fields)
}
