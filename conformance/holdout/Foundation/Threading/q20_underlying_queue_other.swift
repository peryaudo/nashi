// SPDX-License-Identifier: Apache-2.0
// Q20: a dispatch queue of the probe's own with a specific value set as underlyingQueue of an
// empty queue reads back as that object, and 2 added block(s) run on it.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var checks: [[Bool]] = []
    var log: [String] = []
    var completions = 0
    var counts: [Int] = [0, 0, 0, 0, 0, 0, 0]
    var flag = false
    var live = true
    var running = 0
    var saw: [Int] = []
    var earlierDone = 0
    var laterStarted = 0
    var barrier: [Int] = []
    var laterSawBarrier: [Bool] = []
    var names: [String] = []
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

private final class SpecificKey: @unchecked Sendable {
    let key = DispatchSpecificKey<Int>()
}

func probe_Foundation_Threading_q20_underlying_queue_other(_ r: Recorder) {
    let box = Box()
    let specific = SpecificKey()
    let dispatch = DispatchQueue(label: "probe.Threading.q20_underlying_queue_other")
    dispatch.setSpecific(key: specific.key, value: 11)
    let queue = OperationQueue()
    queue.underlyingQueue = dispatch
    r.record("read_back_same", queue.underlyingQueue === dispatch)
    for _ in 0..<2 {
        queue.addOperation {
            let seen = DispatchQueue.getSpecific(key: specific.key)
            box.change { box.saw.append(seen ?? -1) }
        }
    }
    queue.waitUntilAllOperationsAreFinished()
    r.record("specific_seen", box.read { box.saw })
}
