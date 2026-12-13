// SPDX-License-Identifier: Apache-2.0
// Y1: as y1_copy_calls_copy_with, with a copy that changes a field.
import Foundation
import ProbeKit

private final class Counter: NSObject, NSCopying {
    var n: Int
    var calls = 0
    init(_ n: Int) { self.n = n }
    func copy(with zone: NSZone? = nil) -> Any {
        calls += 1
        return Counter(n + 1)
    }
}

func probe_Foundation_NSObject_y1_copy_calls_copy_with_other(_ r: Recorder) {
    let c = Counter(1)
    _ = c.copy()
    let d = c.copy() as? Counter
    r.record("calls", c.calls)
    r.record("copy_n", d?.n)
    r.record("original_n", c.n)
}
