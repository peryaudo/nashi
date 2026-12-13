// SPDX-License-Identifier: Apache-2.0
// S2: the description of a subclass instance names the class.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func masked(_ text: String, _ o: AnyObject) -> String { text.replacingOccurrences(of: hex(o), with: "ADDR") }


private final class S2Sub: NSObject {}

func probe_Foundation_NSObject_s2_sub_description(_ r: Recorder) {
    let o = S2Sub()
    r.record("matches", o.description == "<" + NSStringFromClass(S2Sub.self) + ": 0x" + hex(o) + ">")
    r.record("has_class_name", o.description.contains(NSStringFromClass(S2Sub.self)))
}
