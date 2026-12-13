// SPDX-License-Identifier: Apache-2.0
// S2: as s2_sub_description, with an unrelated subclass.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func masked(_ text: String, _ o: AnyObject) -> String { text.replacingOccurrences(of: hex(o), with: "ADDR") }


private class S2Base: NSObject {}
private final class S2Leaf: S2Base {}

func probe_Foundation_NSObject_s2_sub_description_other(_ r: Recorder) {
    let o = S2Leaf()
    r.record("matches", o.description == "<" + NSStringFromClass(S2Leaf.self) + ": 0x" + hex(o) + ">")
    r.record("base_name", o.description.contains(NSStringFromClass(S2Base.self) + ":"))
}
