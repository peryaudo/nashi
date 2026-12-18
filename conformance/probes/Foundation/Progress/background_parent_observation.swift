// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject, @unchecked Sendable {
    var worker: Thread?
    var events: [Bool] = []
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        events.append(Thread.current === worker)
    }
}

func probe_Foundation_Progress_background_parent_observation(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 5)
    let observer = Observer()
    p.addObserver(observer, forKeyPath: "fractionCompleted", options: [.new], context: nil)
    let done = DispatchSemaphore(value: 0)
    Thread.detachNewThread {
        observer.worker = Thread.current
        c.completedUnitCount = 5
        done.signal()
    }
    let received = done.wait(timeout: .now() + 0.2) == .success
    r.record("received", received)
    if received {
        p.removeObserver(observer, forKeyPath: "fractionCompleted")
        r.record("onWorker", observer.events)
    }
}
