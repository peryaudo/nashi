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

func probe_Foundation_Progress_ancestor_signals_stop(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 6)
    let g = Progress(totalUnitCount: 10, parent: c, pendingUnitCount: 6)
    
    let parent = Signal()
    let child = Signal()
    let grandchild = Signal()
    p.cancellationHandler = { parent.call() }
    c.cancellationHandler = { child.call() }
    g.cancellationHandler = { grandchild.call() }
    p.cancel()
    r.record("parent", parent.wait())
    r.record("child", child.wait())
    r.record("grandchild", grandchild.wait())
}
