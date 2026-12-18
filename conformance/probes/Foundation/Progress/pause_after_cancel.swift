// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Signal: @unchecked Sendable {
    private let lock = NSLock()
    private let semaphore = DispatchSemaphore(value: 0)
    private var sameThread: [Bool] = []
    private let caller = Thread.current
    func call() {
        lock.lock()
        sameThread.append(Thread.current === caller)
        lock.unlock()
        semaphore.signal()
    }
    func wait() -> Bool { semaphore.wait(timeout: .now() + 0.08) == .success }
    func values() -> [Bool] {
        lock.lock()
        defer { lock.unlock() }
        return sameThread
    }
}

func probe_Foundation_Progress_pause_after_cancel(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let log = Signal()
    p.cancel()
    p.pausingHandler = { log.call() }
    p.pause()
    r.record("handler", log.wait())
    r.record("flags", [p.isCancelled, p.isPaused])
}
