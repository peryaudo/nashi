// SPDX-License-Identifier: Apache-2.0
// S4: String(describing:), String(reflecting:) and interpolation of the three S3 objects.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func defaultText(_ o: NSObject) -> String { "<" + NSStringFromClass(type(of: o)) + ": 0x" + hex(o) + ">" }


private final class DescOnly: NSObject { override var description: String { "D" } }
private final class DebugOnly: NSObject { override var debugDescription: String { "G" } }

func probe_Foundation_NSObject_s4_string_conversions(_ r: Recorder) {
    let p = NSObject()
    let d = DescOnly()
    let g = DebugOnly()
    r.record("plain_describing_is_description", String(describing: p) == p.description)
    r.record("plain_reflecting_is_debug", String(reflecting: p) == p.debugDescription)
    r.record("plain_interpolation_is_description", "\(p)" == p.description)
    r.record("desc_describing", String(describing: d))
    r.record("desc_reflecting_is_default", String(reflecting: d) == defaultText(d))
    r.record("desc_interpolation", "\(d)")
    r.record("debug_describing_is_default", String(describing: g) == defaultText(g))
    r.record("debug_reflecting", String(reflecting: g))
    r.record("debug_interpolation_is_default", "\(g)" == defaultText(g))
}
