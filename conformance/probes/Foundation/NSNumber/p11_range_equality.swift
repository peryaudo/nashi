// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p11_range_equality(_ r: Recorder) {
    let a = NSValue(range: NSRange(location: 4, length: 10))
    let b = NSValue(range: NSRange(location: 4, length: 10))
    let c = NSValue(range: NSRange(location: 4, length: 11))
    let p = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
    defer { p.deallocate() }
    let d = NSValue(pointer: p)
    r.record("equalIsEqual", a.isEqual(to: b))
    r.record("equalHashEqual", a.hash == b.hash)
    r.record("otherLength", a.isEqual(to: c))
    r.record("againstPointer", a.isEqual(to: d))
}
