// SPDX-License-Identifier: Apache-2.0
// T36: Thread.exit() called three functions below the block of a Thread(block:): nothing after
// it runs at any level (the log), and each of two observers of NSThreadWillExit for the thread
// gets it once.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var log: [String] = []
    var counts = [0, 0]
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

private func f(_ box: Box) {
    box.change { box.log.append("f") }
    g(box)
    box.change { box.log.append("f after") }
}

private func g(_ box: Box) {
    box.change { box.log.append("g") }
    h(box)
    box.change { box.log.append("g after") }
}

private func h(_ box: Box) {
    box.change { box.log.append("h") }
    Thread.exit()
    box.change { box.log.append("h after") }
}

func probe_Foundation_Threading_t36_exit_nested_other(_ r: Recorder) {
    let box = Box()
    let center = NotificationCenter.default
    let t = Thread {
        box.change { box.log.append("block") }
        f(box)
        box.change { box.log.append("block after") }
    }
    let first = center.addObserver(forName: .NSThreadWillExit, object: t, queue: nil) { _ in
        box.change { box.counts[0] += 1 }
    }
    let second = center.addObserver(forName: .NSThreadWillExit, object: t, queue: nil) { _ in
        box.change { box.counts[1] += 1 }
    }
    t.start()
    let finished = box.waitFor { t.isFinished }
    center.removeObserver(first)
    center.removeObserver(second)
    r.record("log", box.read { box.log })
    r.record("first_observer_deliveries", box.read { box.counts[0] })
    r.record("second_observer_deliveries", box.read { box.counts[1] })
    r.record("finished", finished)
}
