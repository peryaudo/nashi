// SPDX-License-Identifier: Apache-2.0
// S6: sortedArray(_:context:) on 10, 40, 20, 30 with a pointer to a flag that reverses the order: the result and whether the pointer received equals the one passed.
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

func probe_Foundation_NSArray_s6_function_pointer_context_other(_ r: Recorder) {
    let a = nums([10, 40, 20, 30])
    var c = Ctx(reverse: 1, received: 0)
    let (s, samePointer) = withUnsafeMutablePointer(to: &c) { p -> ([Any], Bool) in
        let raw = UnsafeMutableRawPointer(p)
        let s = a.sortedArray(cfun, context: raw)
        return (s, p.pointee.received == Int(bitPattern: raw))
    }
    r.record("sorted", intsOf(s))
    r.record("same_pointer", samePointer)
}
