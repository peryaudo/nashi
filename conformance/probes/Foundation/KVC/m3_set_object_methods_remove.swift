// SPDX-License-Identifier: Apache-2.0
// M3: remove with only addTagsObject:/removeTagsObject: through mutableSetValue(forKey:).
import Foundation
import ProbeKit

private final class Tags: NSObject {
    var store: Set<String> = ["a", "c"]
    var log: [String] = []
    @objc var tags: NSSet { NSSet(array: Array(store)) }
    @objc(addTagsObject:) func addTagsObject(_ o: Any) {
        log.append("addObject:\(o as! String)")
        store.insert(o as! String)
    }
    @objc(removeTagsObject:) func removeTagsObject(_ o: Any) {
        log.append("removeObject:\(o as! String)")
        store.remove(o as! String)
    }
}

func probe_Foundation_KVC_m3_set_object_methods_remove(_ r: Recorder) {
    let o = Tags()
    o.mutableSetValue(forKey: "tags").remove("c")
    r.record("log", o.log)
    r.record("store", o.store.sorted())
}
