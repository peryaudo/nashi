// SPDX-License-Identifier: Apache-2.0
// Compile probe: a @convention(block) value converts to AnyObject and NSStringFromClass takes its class.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_compile_type_block_convention(_ r: Recorder) {
    let b: @convention(block) () -> Void = { }
    let o: AnyObject = unsafeBitCast(b, to: AnyObject.self)
    let s: String = NSStringFromClass(type(of: o))
    _ = s
    r.record("compiled", true)
}
