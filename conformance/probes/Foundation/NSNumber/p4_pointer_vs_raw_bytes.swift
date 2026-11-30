// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p4_pointer_vs_raw_bytes(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    defer { p.deallocate() }
    let held = UnsafeRawPointer(p)
    let pointerValue = NSValue(pointer: held)
    let rawValue = withUnsafeBytes(of: held) { NSValue(bytes: $0.baseAddress!, objCType: "^v") }
    r.record("isEqual", pointerValue.isEqual(to: rawValue))
    r.record("rawPointerValueSame", rawValue.pointerValue == p)
    r.record("rawObjCType", String(cString: rawValue.objCType))
}
