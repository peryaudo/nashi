// SPDX-License-Identifier: Apache-2.0
// S3: a subclass that overrides only description.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func masked(_ text: String, _ o: AnyObject) -> String { text.replacingOccurrences(of: hex(o), with: "ADDR") }


private final class DescOnly: NSObject {
    override var description: String { "D" }
}

func probe_Foundation_NSObject_s3_override_description(_ r: Recorder) {
    let o = DescOnly()
    r.record("description", o.description)
    r.record("debug", masked(o.debugDescription, o))
}
