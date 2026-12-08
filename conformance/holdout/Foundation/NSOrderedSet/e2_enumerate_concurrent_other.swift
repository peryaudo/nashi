// SPDX-License-Identifier: Apache-2.0
// E2: enumerateObjects(options: .concurrent) over 0..<30.
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSOrderedSet_e2_enumerate_concurrent_other(_ r: Recorder) {
    let lock = NSLock()
    var at: [Int] = []
    onum(Array(0..<30)).enumerateObjects(options: .concurrent) { _, k, _ in
        lock.lock()
        at.append(k)
        lock.unlock()
    }
    r.record("sorted", at.sorted())
}
