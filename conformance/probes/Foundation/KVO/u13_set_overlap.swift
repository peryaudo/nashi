// SPDX-License-Identifier: Apache-2.0
// U13: replacement with a member shared by the old and new sets.
import Foundation
import ProbeKit

private final class Tags: NSObject {
    var store = ["a", "b"]
    @objc var tags: NSSet { NSSet(array: store) }
}

private final class Observer: NSObject {
    var log: [[String: Any]] = []

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        var entry: [String: Any] = [:]
        if let kind = change?[.kindKey] as? NSNumber {
            entry["kind"] = kind.intValue
        }
        if let prior = change?[.notificationIsPriorKey] as? NSNumber {
            entry["prior"] = prior.boolValue
        }
        for (key, name) in [(NSKeyValueChangeKey.oldKey, "old"), (.newKey, "new")] {
            if let value = change?[key] {
                if let set = value as? NSSet, let members = set.allObjects as? [String] {
                    entry[name] = members.sorted()
                } else {
                    entry[name] = value is NSNull ? "NSNull" : "other"
                }
            }
        }
        log.append(entry)
    }
}

func probe_Foundation_KVO_u13_set_overlap(_ r: Recorder) {
    let model = Tags()
    let observer = Observer()
    model.addObserver(observer, forKeyPath: "tags", options: [.old, .new, .prior], context: nil)
    let replacement: Set<AnyHashable> = ["b", "c"]
    model.willChangeValue(forKey: "tags", withSetMutation: .set, using: replacement)
    model.store = ["b", "c"]
    model.didChangeValue(forKey: "tags", withSetMutation: .set, using: replacement)
    model.removeObserver(observer, forKeyPath: "tags")
    r.record("log", observer.log)
}
