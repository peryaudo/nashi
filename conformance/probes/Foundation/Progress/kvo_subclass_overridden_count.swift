// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject {
    var events: [[String: String]] = []

    private func show(_ value: Any?) -> String {
        guard let value else { return "<absent>" }
        if value is NSNull { return "<null>" }
        if let number = value as? NSNumber { return number.stringValue }
        if let url = value as? URL { return url.absoluteString }
        if let string = value as? String { return string }
        return "<other>"
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        events.append([
            "key": keyPath ?? "",
            "prior": String(change?[.notificationIsPriorKey] as? Bool ?? false),
            "old": show(change?[.oldKey]),
            "new": show(change?[.newKey])
        ])
    }

    func record(_ stage: String, in r: Recorder) {
        r.record(stage, events)
        events.removeAll()
    }
}

private final class Child: Progress, @unchecked Sendable {
    override var completedUnitCount: Int64 {
        get { super.completedUnitCount }
        set { super.completedUnitCount = newValue }
    }
}

func probe_Foundation_Progress_kvo_subclass_overridden_count(_ r: Recorder) {
    let p = Child(parent: nil)
    p.totalUnitCount = 10
    let observer = Observer()
    let key = "completedUnitCount"
    r.record("automatic", Child.automaticallyNotifiesObservers(forKey: key))
    p.addObserver(observer, forKeyPath: key, options: [.prior, .old, .new], context: nil)
    p.completedUnitCount = 5
    observer.record("new", in: r)
    r.record("count", p.completedUnitCount)
    r.record("fraction", p.fractionCompleted)
    p.completedUnitCount = 5
    observer.record("same", in: r)
    p.removeObserver(observer, forKeyPath: key)
}
