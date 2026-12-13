// SPDX-License-Identifier: Apache-2.0
// S3: debugDescription against description for a plain NSObject.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func masked(_ text: String, _ o: AnyObject) -> String { text.replacingOccurrences(of: hex(o), with: "ADDR") }


func probe_Foundation_NSObject_s3_debug_default(_ r: Recorder) {
    let o = NSObject()
    r.record("same", o.debugDescription == o.description)
    r.record("debug_masked", masked(o.debugDescription, o))
}
