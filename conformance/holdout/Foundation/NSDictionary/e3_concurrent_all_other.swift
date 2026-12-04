// SPDX-License-Identifier: Apache-2.0
// E3: enumerateKeysAndObjects(options: .concurrent, using:) on 30 entries: the number of calls and the keys seen, sorted.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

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

func probe_Foundation_NSDictionary_e3_concurrent_all_other(_ r: Recorder) {
    let d = NSDictionary(objects: (0..<30).map { num($0) }, forKeys: (0..<30).map { str(String(format: "k%02d", $0)) })
    let seen = Locked()
    d.enumerateKeysAndObjects(options: .concurrent, using: { k, _, _ in seen.add(k as? String) })
    r.record("calls", seen.calls)
    r.record("keys", seen.strings.sorted())
}
