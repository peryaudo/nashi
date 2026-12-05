// SPDX-License-Identifier: Apache-2.0
// S9: sortedArray(_:context:hint:) on 1 to 12 with the hint taken before 50 is inserted at 0 and 6 removed: the result and whether it equals sortedArray(_:context:).
import Foundation
import ProbeKit

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

/// The context of a comparison function: a flag it reads and the address it received.
private struct Ctx {
    var reverse: Int
    var received: Int
}

/// A comparison function of intValue, ascending, or descending when the context's flag is 1; it stores the address it received.
private func cfun(_ x: Any, _ y: Any, _ ctx: UnsafeMutableRawPointer?) -> Int {
    let d = (x as! NSNumber).intValue - (y as! NSNumber).intValue
    let sign = d < 0 ? -1 : (d > 0 ? 1 : 0)
    guard let ctx = ctx else { return sign }
    let c = ctx.assumingMemoryBound(to: Ctx.self)
    c.pointee.received = Int(bitPattern: ctx)
    return c.pointee.reverse == 1 ? -sign : sign
}

func probe_Foundation_NSArray_s9_hint_used_other(_ r: Recorder) {
    let m = NSMutableArray(array: Array(1...12))
    let hint = m.sortedArrayHint
    m.insert(50, at: 0)
    m.removeObject(at: 6)
    let s = m.sortedArray(cfun, context: nil, hint: hint)
    r.record("sorted", intsOf(s))
    r.record("equals_unhinted", (s as NSArray).isEqual(to: m.sortedArray(cfun, context: nil)))
}
