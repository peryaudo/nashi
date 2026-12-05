// SPDX-License-Identifier: Apache-2.0
// S10: sortedArray(_:context:hint:) with a hint of eight zero bytes that no array produced: the result. May end the process.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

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

func probe_Foundation_NSArray_s10_hint_zero_bytes(_ r: Recorder) {
    let a = nums([3, 1, 2])
    let s = a.sortedArray(cfun, context: nil, hint: Data(count: 8))
    r.record("sorted", intsOf(s))
}
