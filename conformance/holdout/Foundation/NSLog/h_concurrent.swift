// SPDX-License-Identifier: Apache-2.0
// U4: concurrent calls with another shape.
import Foundation
import ProbeKit

private final class Counter: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0
    func add() {
        lock.lock()
        count += 1
        lock.unlock()
    }
    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return count
    }
}

func probe_Foundation_NSLog_h_concurrent(_ r: Recorder) {
    let counter = Counter()
    DispatchQueue.concurrentPerform(iterations: 4) { i in
        for _ in 0..<30 {
            NSLog("worker %d", Int32(i))
            counter.add()
        }
    }
    r.record("returned_calls", counter.value)
}
