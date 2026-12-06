// SPDX-License-Identifier: Apache-2.0
// N4: the names are delivered by a center like any name: a post of NSWillBecomeMultiThreaded
// with a token object of the probe's, then of NSDidBecomeSingleThreaded, each reaching only its
// own observer;
// counts: [NSDidBecomeSingleThreaded observer, NSWillBecomeMultiThreaded observer].
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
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

func probe_Foundation_Threading_n4_ordinary_names_other(_ r: Recorder) {
    let box = Box()
    let center = NotificationCenter.default
    let token = NSObject()
    let did = center.addObserver(forName: .NSDidBecomeSingleThreaded, object: token, queue: nil) { _ in
        box.change { box.counts[0] += 1 }
    }
    let will = center.addObserver(forName: .NSWillBecomeMultiThreaded, object: token, queue: nil) { _ in
        box.change { box.counts[1] += 1 }
    }
    center.post(name: .NSWillBecomeMultiThreaded, object: token)
    r.record("after_first_post", box.read { box.counts })
    center.post(name: .NSDidBecomeSingleThreaded, object: token)
    r.record("after_second_post", box.read { box.counts })
    center.removeObserver(did)
    center.removeObserver(will)
    _ = token
}
