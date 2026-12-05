// SPDX-License-Identifier: Apache-2.0
// S9: sortedArray(_:context:hint:) with the hint of ten strings: the result.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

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

func probe_Foundation_NSArray_s9_hint_from_other_array(_ r: Recorder) {
    let m = NSMutableArray(array: Array(1...20))
    let hint = m.sortedArrayHint
    m.add(0)
    m.insert(21, at: 3)
    let other = strs(["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"]).sortedArrayHint
    let s = m.sortedArray(cfun, context: nil, hint: other)
    r.record("sorted", intsOf(s))
    _ = hint
}
