// SPDX-License-Identifier: Apache-2.0
// S3: a subclass that overrides only debugDescription.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func defaultText(_ o: NSObject) -> String { "<" + NSStringFromClass(type(of: o)) + ": 0x" + hex(o) + ">" }


private final class DebugOnly: NSObject {
    override var debugDescription: String { "G" }
}

func probe_Foundation_NSObject_s3_override_debug(_ r: Recorder) {
    let o = DebugOnly()
    r.record("description_is_default", o.description == defaultText(o))
    r.record("debug", o.debugDescription)
}
