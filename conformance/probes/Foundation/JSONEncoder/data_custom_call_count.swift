// SPDX-License-Identifier: Apache-2.0
// The closure runs once for each data value.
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

func probe_Foundation_JSONEncoder_data_custom_call_count(_ r: Recorder) {
    let counter = Counter()
    let e = JSONEncoder()
    e.dataEncodingStrategy = .custom { _, encoder in
        counter.bump()
        var c = encoder.singleValueContainer()
        try c.encode(0)
    }
    let d = try? e.encode([Data([1]), Data([2])])
    r.record("encoded", d != nil)
    r.record("calls", counter.value)
}
