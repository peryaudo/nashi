// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p1_pointer_round_trip(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    defer { p.deallocate() }
    let v = NSValue(pointer: p)
    r.record("same", v.pointerValue == p)
    r.record("objCType", String(cString: v.objCType))
}
