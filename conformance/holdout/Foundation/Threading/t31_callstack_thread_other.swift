// SPDX-License-Identifier: Apache-2.0
// T31: callStackSymbols and callStackReturnAddresses read on a thread detached with
// Thread.detachNewThread(_:): each is not empty, and their counts are equal.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var done = false
    var checks: [Bool] = []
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

func probe_Foundation_Threading_t31_callstack_thread_other(_ r: Recorder) {
    let box = Box()
    Thread.detachNewThread {
        let symbols = Thread.callStackSymbols
        let addresses = Thread.callStackReturnAddresses
        let checks = [!symbols.isEmpty, !addresses.isEmpty, symbols.count == addresses.count]
        box.change { box.checks = checks; box.done = true }
    }
    let done = box.waitFor { box.done }
    r.record("done", done)
    r.record("symbols_non_empty_addresses_non_empty_counts_equal", box.read { box.checks })
}
