// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v19_getValue_pointer(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    defer { p.deallocate() }
    let v = NSValue(pointer: p)
    var plain: UnsafeRawPointer? = nil
    withUnsafeMutableBytes(of: &plain) { v.getValue($0.baseAddress!) }
    var sized: UnsafeRawPointer? = nil
    withUnsafeMutableBytes(of: &sized) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("same", plain == UnsafeRawPointer(p))
    r.record("sameAsSized", plain == sized)
}
