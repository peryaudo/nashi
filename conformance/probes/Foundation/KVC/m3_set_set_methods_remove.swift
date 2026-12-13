// SPDX-License-Identifier: Apache-2.0
// M3: remove with only addTags:/removeTags: through mutableSetValue(forKey:).
import Foundation
import ProbeKit

private final class Tags: NSObject {
    var store: Set<String> = ["a", "c"]
    var log: [String] = []
    @objc var tags: NSSet { NSSet(array: Array(store)) }
    @objc(addTags:) func addTags(_ s: NSSet) {
        let values = s.allObjects.compactMap { $0 as? String }.sorted()
        log.append("addSet:\(values)")
        store.formUnion(values)
    }
    @objc(removeTags:) func removeTags(_ s: NSSet) {
        let values = s.allObjects.compactMap { $0 as? String }.sorted()
        log.append("removeSet:\(values)")
        store.subtract(values)
    }
}

func probe_Foundation_KVC_m3_set_set_methods_remove(_ r: Recorder) {
    let o = Tags()
    o.mutableSetValue(forKey: "tags").remove("c")
    r.record("log", o.log)
    r.record("store", o.store.sorted())
}
