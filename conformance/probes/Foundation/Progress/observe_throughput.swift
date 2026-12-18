// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject {
    var events: [[String]] = []
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        events.append([(change?[.oldKey] as? NSNumber)?.stringValue ?? "nil", (change?[.newKey] as? NSNumber)?.stringValue ?? "nil"])
    }
}

func probe_Foundation_Progress_observe_throughput(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let observer = Observer()
    p.addObserver(observer, forKeyPath: "throughput", options: [.old, .new], context: nil)
    p.throughput = 2000
    p.throughput = nil
    p.removeObserver(observer, forKeyPath: "throughput")
    r.record("events", observer.events)
}
