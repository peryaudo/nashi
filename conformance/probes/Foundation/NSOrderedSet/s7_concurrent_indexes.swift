// SPDX-License-Identifier: Apache-2.0
// S7: indexes(options: .concurrent) over 0..<100 passing the multiples of 3: the sorted result and the number of calls.
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSOrderedSet_s7_concurrent_indexes(_ r: Recorder) {
    let s = onum(Array(0..<100))
    let lock = NSLock()
    var calls = 0
    let ix = s.indexes(options: .concurrent, ofObjectsPassingTest: { x, _, _ in
        lock.lock()
        calls += 1
        lock.unlock()
        return num(x) % 3 == 0
    })
    r.record("calls", calls)
    r.record("indexes", Array(ix))
}
