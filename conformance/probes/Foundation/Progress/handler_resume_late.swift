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

func probe_Foundation_Progress_handler_resume_late(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
      let log = Signal()
      p.pause()
    
      p.resume()
    p.resumingHandler = { log.call() }
      r.record("deliveredAtReturn", !log.values().isEmpty)
      r.record("received", log.wait())
      r.record("sameCaller", log.values())
      r.record("flags", [p.isCancelled, p.isPaused])
      r.record("handlerPresent", p.resumingHandler != nil)
}
