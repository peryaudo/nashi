// SPDX-License-Identifier: Apache-2.0
// S1: the text of NSObject().description against hex address variants.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func masked(_ text: String, _ o: AnyObject) -> String { text.replacingOccurrences(of: hex(o), with: "ADDR") }


func probe_Foundation_NSObject_s1_description_format(_ r: Recorder) {
    let o = NSObject()
    let d = o.description
    let hexLower = hex(o)
    r.record("lower", d == "<NSObject: 0x" + hexLower + ">")
    r.record("upper", d == "<NSObject: 0x" + hexLower.uppercased() + ">")
    r.record("padded", d == "<NSObject: 0x" + String(repeating: "0", count: max(0, 16 - hexLower.count)) + hexLower + ">")
    r.record("no_prefix", d == "<NSObject: " + hexLower + ">")
    r.record("masked", masked(d, o))
}
