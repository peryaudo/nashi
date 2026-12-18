// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject {
    var events: [[String]] = []
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        guard let p = object as? Progress else { return }
        events.append([keyPath ?? "", String(change?[.notificationIsPriorKey] as? Bool ?? false), String(p.completedUnitCount), String(p.fractionCompleted), String(p.isFinished)])
    }
}

func probe_Foundation_Progress_kvo_multiple_keys(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let observer = Observer()
    let keys = ["completedUnitCount", "fractionCompleted", "finished"]
    for key in keys { p.addObserver(observer, forKeyPath: key, options: [.prior, .old, .new], context: nil) }
    p.completedUnitCount = 10
    for key in keys { p.removeObserver(observer, forKeyPath: key) }
    r.record("events", observer.events)
}
