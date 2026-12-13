// SPDX-License-Identifier: Apache-2.0
// U4: concurrent NSLogv calls all return.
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

func probe_Foundation_NSLog_u4_concurrent_logv(_ r: Recorder) {
    let counter = Counter()
    DispatchQueue.concurrentPerform(iterations: 8) { i in
        for _ in 0..<25 {
            _ = withVaList([Int32(i)]) { NSLogv("%d", $0) }
            counter.add()
        }
    }
    r.record("returned_calls", counter.value)
}
