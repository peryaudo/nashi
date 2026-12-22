// SPDX-License-Identifier: Apache-2.0
// Self-check of the Linux probe runner: a probe that drives the run loop gets what it put on
// the main queue and on the run loop, and runs on the main thread.
import Foundation
import ProbeKit

@MainActor
func probe_ProbeKitSelfTest_Host_run_loop(_ r: Recorder) {
    let order = SelfTestOrder()
    DispatchQueue.main.async { order.add("queue") }
    RunLoop.current.perform { order.add("perform") }
    var finished = false
    // limit: the 900 seconds of harness/hang_limit.py, in the longest runs of ProbeRunLoop.
    for _ in 0..<900 where !finished {
        finished = ProbeRunLoop.run(until: { order.all.count == 2 }, timeout: ProbeRunLoop.longestRun)
    }
    r.record("finished", finished)
    r.record("ran", order.all.sorted())
    r.record("main_thread", Thread.isMainThread)
}

private final class SelfTestOrder: @unchecked Sendable {
    private let lock = NSLock()
    private var items: [String] = []

    func add(_ item: String) {
        lock.lock()
        items.append(item)
        lock.unlock()
    }

    var all: [String] {
        lock.lock()
        defer { lock.unlock() }
        return items
    }
}
