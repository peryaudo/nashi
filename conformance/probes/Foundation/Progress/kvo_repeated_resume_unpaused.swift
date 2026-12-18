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

func probe_Foundation_Progress_kvo_repeated_resume_unpaused(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let observer = Observer()
    p.addObserver(observer, forKeyPath: "paused", options: [.prior, .old, .new], context: nil)

    p.resume()
    observer.record("initialResume", in: r)
    r.record("initialResumeValue", p.isPaused)
    p.pause()
    observer.record("pause", in: r)
    r.record("pauseValue", p.isPaused)
    p.resume()
    observer.record("resume", in: r)
    r.record("resumeValue", p.isPaused)
    p.resume()
    observer.record("secondResume", in: r)
    r.record("secondResumeValue", p.isPaused)
    p.removeObserver(observer, forKeyPath: "paused")
}
