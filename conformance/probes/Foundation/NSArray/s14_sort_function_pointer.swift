// SPDX-License-Identifier: Apache-2.0
// S14: sort(_:context:) with the function of S6 and a pointer to the reversing flag: the contents.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift integers.
private func mnums(_ v: [Int]) -> NSMutableArray { NSMutableArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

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

func probe_Foundation_NSArray_s14_sort_function_pointer(_ r: Recorder) {
    let m = mnums([3, 1, 2])
    var c = Ctx(reverse: 1, received: 0)
    withUnsafeMutablePointer(to: &c) { p in
        m.sort(cfun, context: UnsafeMutableRawPointer(p))
    }
    r.record("contents", ints(m))
}
