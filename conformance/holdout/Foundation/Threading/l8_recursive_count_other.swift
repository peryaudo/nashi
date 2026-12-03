// SPDX-License-Identifier: Apache-2.0
// L8: an NSRecursiveLock taken 4 times by the probe (try, before, lock, lock): after 3 unlock()
// calls a try() of another thread is false, after the last it is true.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var done = 0
    var results: [Bool] = []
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

func probe_Foundation_Threading_l8_recursive_count_other(_ r: Recorder) {
    let lock = NSRecursiveLock()
    let box = Box()
    var taken: [Bool] = []
    taken.append(lock.try())
    taken.append(lock.lock(before: Date(timeIntervalSinceNow: 0.05)))
    lock.lock()
    taken.append(true)
    lock.lock()
    taken.append(true)
    func workerTry(_ index: Int) -> Bool {
        let worker = Thread {
            let got = lock.try()
            if got { lock.unlock() }
            box.change { box.results.append(got); box.done += 1 }
        }
        worker.start()
        return box.waitFor { box.done == index }
    }
    let takes = taken.filter { $0 }.count
    for _ in 0..<max(takes - 1, 0) { lock.unlock() }
    let firstDone = workerTry(1)
    if takes > 0 { lock.unlock() }
    let secondDone = workerTry(2)
    r.record("taken", taken)
    r.record("workers_done", [firstDone, secondDone])
    r.record("worker_try", box.read { box.results })
}
