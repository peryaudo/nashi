// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject {
    let parent: Progress
    let child: Progress
    var events: [[String: Any]] = []
    private var didReenter = false

    init(parent: Progress, child: Progress) {
        self.parent = parent
        self.child = child
        super.init()
    }

    private func state(_ event: String) -> [String: Any] {
        [
            "event": event,
            "parentTotal": parent.totalUnitCount,
            "parentCompleted": parent.completedUnitCount,
            "parentFraction": parent.fractionCompleted,
            "childTotal": child.totalUnitCount,
            "childCompleted": child.completedUnitCount,
            "childFraction": child.fractionCompleted
        ]
    }

    func mark(_ event: String) {
        events.append(state(event))
    }

    private func value(_ raw: Any?, for key: String) -> Any {
        guard let raw else { return "<absent>" }
        if raw is NSNull { return "<null>" }
        guard let number = raw as? NSNumber else { return "<non-numeric>" }
        if key == "fractionCompleted" { return number.doubleValue }
        return number.int64Value
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        guard let progress = object as? Progress, let key = keyPath else { return }
        let prior = change?[.notificationIsPriorKey] as? Bool ?? false
        var event = state("notification")
        event["object"] = progress === child ? "child" : "parent"
        event["key"] = key
        event["prior"] = prior
        event["old"] = value(change?[.oldKey], for: key)
        event["new"] = value(change?[.newKey], for: key)
        events.append(event)

        if progress === child && key == "completedUnitCount" && !prior && !didReenter {
            didReenter = true
            mark("nestedSetterBegin")
            child.completedUnitCount = 10
            mark("nestedSetterReturn")
        }
    }
}

func probe_Foundation_Progress_kvo_reentrant_subsequent_completed(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    let child = Progress(totalUnitCount: 10, parent: parent, pendingUnitCount: 4)
    let observer = Observer(parent: parent, child: child)
    let keys = ["totalUnitCount", "completedUnitCount", "fractionCompleted"]
    for key in keys {
        parent.addObserver(observer, forKeyPath: key, options: [.prior, .old, .new], context: nil)
        child.addObserver(observer, forKeyPath: key, options: [.prior, .old, .new], context: nil)
    }
    observer.mark("outerSetterBegin")
    child.completedUnitCount = 5
    observer.mark("outerSetterReturn")
    for key in keys {
        child.removeObserver(observer, forKeyPath: key)
        parent.removeObserver(observer, forKeyPath: key)
    }
    r.record("events", observer.events)
}
