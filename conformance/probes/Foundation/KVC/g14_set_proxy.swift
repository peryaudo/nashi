// SPDX-License-Identifier: Apache-2.0
// G3: countOf, enumeratorOf and memberOf give a set proxy.
import Foundation
import ProbeKit

private final class Bag: NSObject {
    let store: NSSet = ["a", "b"]
    @objc func countOfTags() -> Int { store.count }
    @objc func enumeratorOfTags() -> NSEnumerator { store.objectEnumerator() }
    @objc func memberOfTags(_ o: Any) -> Any? { store.member(o) }
}

func probe_Foundation_KVC_g14_set_proxy(_ r: Recorder) {
    let v = Bag().value(forKey: "tags")
    r.record("is_set", v is NSSet)
    r.record("is_array", v is NSArray)
    r.record("count", (v as? NSSet)?.count)
}
