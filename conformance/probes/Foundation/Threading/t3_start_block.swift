// SPDX-License-Identifier: Apache-2.0
// T3: start() of a Thread(block:) runs the block once on that thread, which is not the main thread
// and is executing and not finished meanwhile; afterwards it is finished and not executing.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var runs = 0
    var inside: [Bool] = []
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

func probe_Foundation_Threading_t3_start_block(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let current = Thread.current
        let main = Thread.isMainThread
        box.change {
            box.runs += 1
            box.inside = [current === box.thread, main, box.thread?.isExecuting ?? false, box.thread?.isFinished ?? true]
        }
    }
    box.change { box.thread = t }
    t.start()
    _ = box.waitFor { box.runs >= 1 }
    let finished = box.waitFor { t.isFinished }
    r.record("runs", box.read { box.runs })
    r.record("inside_current_main_executing_finished", box.read { box.inside })
    r.record("after_finished_executing", [finished, t.isExecuting])
    r.record("not_probe_thread", t !== Thread.current)
}
