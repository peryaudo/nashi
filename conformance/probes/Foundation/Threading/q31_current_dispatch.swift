// SPDX-License-Identifier: Apache-2.0
// Q31: OperationQueue.current inside a block run by DispatchQueue.global().async (whether nil),
// and inside a block given directly to async of a dispatch queue that is the underlyingQueue of
// an operation queue of the probe's own (whether nil, whether that operation queue).
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var done = [false, false]
    var globalNil = false
    var underlying: [Bool] = []
    func change(_ body: () -> Void) {
        gate.lock()
        body()
        gate.broadcast()
        gate.unlock()
    }
    func read<T>(_ body: () -> T) -> T {
        gate.lock()
        defer { gate.unlock() }
        return body()
    }
    func waitFor(_ seconds: Double = 0.5, _ predicate: () -> Bool) -> Bool {
        gate.lock()
        defer { gate.unlock() }
        let end = Date(timeIntervalSinceNow: seconds)
        while !predicate() {
            let now = Date()
            if now >= end { break }
            _ = gate.wait(until: min(end, now.addingTimeInterval(0.02)))
        }
        return predicate()
    }
}

func probe_Foundation_Threading_q31_current_dispatch(_ r: Recorder) {
    let box = Box()
    DispatchQueue.global().async {
        let isNil = OperationQueue.current == nil
        box.change { box.globalNil = isNil; box.done[0] = true }
    }
    let dispatchQueue = DispatchQueue(label: "probe.Threading.q31_current_dispatch")
    let queue = OperationQueue()
    queue.underlyingQueue = dispatchQueue
    dispatchQueue.async {
        let current = OperationQueue.current
        let checks = [current == nil, current === queue]
        box.change { box.underlying = checks; box.done[1] = true }
    }
    let done = box.waitFor { box.done[0] && box.done[1] }
    r.record("done", done)
    r.record("global_nil", box.read { box.globalNil })
    r.record("underlying_nil_is_queue", box.read { box.underlying })
}
