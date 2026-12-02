// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v16_withObjCType_pointer(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    defer { p.deallocate() }
    let held = UnsafeRawPointer(p)
    let v = withUnsafeBytes(of: held) { NSValue($0.baseAddress!, withObjCType: "^v") }
    r.record("pointerValueSame", v.pointerValue == p)
    r.record("isEqualToPointerValue", v.isEqual(to: NSValue(pointer: held)))
    r.record("objCType", String(cString: v.objCType))
}
