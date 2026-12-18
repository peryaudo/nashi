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

func probe_Foundation_Progress_kvo_setter_fileTotalCount(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.completedUnitCount = 2
    let observer = Observer()
    r.record("initial", p.fileTotalCount)
    p.addObserver(observer, forKeyPath: "fileTotalCount", options: [.prior, .old, .new], context: nil)
    let replacement = 3
    p.fileTotalCount = replacement
    observer.record("new", in: r)
    r.record("newValue", p.fileTotalCount)
    p.fileTotalCount = replacement
    observer.record("same", in: r)
    r.record("sameValue", p.fileTotalCount)

    p.fileTotalCount = nil
    observer.record("nil", in: r)
    r.record("nilValue", p.fileTotalCount)

    p.removeObserver(observer, forKeyPath: "fileTotalCount")
}
