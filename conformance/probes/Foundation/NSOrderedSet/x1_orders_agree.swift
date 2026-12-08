// SPDX-License-Identifier: Apache-2.0
// X1: whether for-in, enumerateObjects, objectEnumerator, array and object(at:) agree on 50 numbers.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// The members of an ordered set read by index, as text.
private func mem(_ s: NSOrderedSet) -> [String] { (0..<s.count).map { txt(s.object(at: $0)) } }

func probe_Foundation_NSOrderedSet_x1_orders_agree(_ r: Recorder) {
    let m = NSMutableOrderedSet()
    for i in (0..<50).map({ ($0 * 7) % 50 }) { m.add(NSNumber(value: i)) }
    let byIndex = mem(m)
    var forIn: [String] = []
    for x in m { forIn.append(txt(x)) }
    var enumerated: [String] = []
    m.enumerateObjects { x, _, _ in enumerated.append(txt(x)) }
    var viaEnumerator: [String] = []
    let e = m.objectEnumerator()
    while let x = e.nextObject() { viaEnumerator.append(txt(x)) }
    let viaArray = m.array.map { txt($0) }
    r.record("order", byIndex)
    r.record("for_in", forIn == byIndex)
    r.record("enumerate", enumerated == byIndex)
    r.record("enumerator", viaEnumerator == byIndex)
    r.record("array", viaArray == byIndex)
}
