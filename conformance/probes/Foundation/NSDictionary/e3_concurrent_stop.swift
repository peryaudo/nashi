// SPDX-License-Identifier: Apache-2.0
// E3: enumerateKeysAndObjects(options: .concurrent, using:) on 50 entries with the stop flag set on the first call: whether there were fewer than 50 calls.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// Values gathered from block calls that may run at once, behind a lock.
private final class Locked {
    let lock = NSLock()
    var calls = 0
    var strings: [String] = []
    func add(_ s: String?) {
        lock.lock()
        calls += 1
        if let s = s { strings.append(s) }
        lock.unlock()
    }
}

func probe_Foundation_NSDictionary_e3_concurrent_stop(_ r: Recorder) {
    let d = NSDictionary(objects: (0..<50).map { num($0) }, forKeys: (0..<50).map { num($0) })
    let seen = Locked()
    d.enumerateKeysAndObjects(options: .concurrent, using: { _, _, stop in
        seen.add(nil)
        stop.pointee = true
    })
    r.record("fewer", seen.calls < 50)
}
