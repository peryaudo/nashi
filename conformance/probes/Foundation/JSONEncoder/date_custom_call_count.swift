// SPDX-License-Identifier: Apache-2.0
// The closure runs once for each date.
import Foundation
import ProbeKit

private final class Counter: @unchecked Sendable {
    private let lock = NSLock()
    private var n = 0
    func bump() {
        lock.lock()
        n += 1
        lock.unlock()
    }
    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return n
    }
}

func probe_Foundation_JSONEncoder_date_custom_call_count(_ r: Recorder) {
    let counter = Counter()
    let e = JSONEncoder()
    e.dateEncodingStrategy = .custom { _, encoder in
        counter.bump()
        var c = encoder.singleValueContainer()
        try c.encode(0)
    }
    let d = try? e.encode([Date(timeIntervalSince1970: 0), Date(timeIntervalSince1970: 1), Date(timeIntervalSince1970: 2)])
    r.record("encoded", d != nil)
    r.record("calls", counter.value)
}
