// SPDX-License-Identifier: Apache-2.0
// The closure is not called when the value has no keys.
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

func probe_Foundation_JSONEncoder_key_custom_no_keys_no_calls(_ r: Recorder) {
    let counter = Counter()
    let e = JSONEncoder()
    e.keyEncodingStrategy = .custom { path in
        counter.bump()
        return path.last!
    }
    let d = try? e.encode([[1, 2], [3]])
    r.record("encoded", d != nil)
    r.record("calls", counter.value)
}
