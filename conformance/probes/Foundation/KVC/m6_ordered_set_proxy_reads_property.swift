// SPDX-License-Identifier: Apache-2.0
// M6: count and element access through a setter-backed ordered-set proxy around edits.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSOrderedSet = NSOrderedSet(array: ["a", "b", "c"])
}

private func record(_ r: Recorder, _ p: NSMutableOrderedSet, _ stage: String) {
    r.record("count_" + stage, p.count)
    r.record("elements_" + stage, (0..<p.count).map { p.object(at: $0) as? String ?? "?" })
    r.record("first_" + stage, p.firstObject as? String ?? "nil")
    r.record("last_" + stage, p.lastObject as? String ?? "nil")
}

func probe_Foundation_KVC_m6_ordered_set_proxy_reads_property(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    record(r, p, "before")
    p.insert("d", at: 1)
    record(r, p, "inserted")
    p.removeObject(at: 0)
    record(r, p, "removed")
}
