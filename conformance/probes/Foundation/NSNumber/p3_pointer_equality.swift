// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p3_pointer_equality(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    defer { p.deallocate() }
    let a = NSValue(pointer: p)
    let b = NSValue(pointer: p)
    let c = NSValue(pointer: p + 8)
    r.record("sameIsEqual", a.isEqual(to: b))
    r.record("sameEqual", a == b)
    r.record("sameHashEqual", a.hash == b.hash)
    r.record("differentIsEqual", a.isEqual(to: c))
}
