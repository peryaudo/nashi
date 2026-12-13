// SPDX-License-Identifier: Apache-2.0
// S8: an UnsafeMutableRawPointer setter given an NSString.
import Foundation
import ProbeKit

private final class PointerHolder: NSObject {
    @objc var p: UnsafeMutableRawPointer? = nil
}

func probe_Foundation_KVC_s8_string_to_pointer(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
    let o = PointerHolder()
    o.p = memory
    let text: NSString = "a string that is too long to be tagged"
    o.setValue(text, forKey: "p")
    r.record("unchanged", o.p == memory)
    r.record("is_nil", o.p == nil)
    withExtendedLifetime(text) {}
    memory.deallocate()
}
