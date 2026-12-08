// G12: debugDescription of an NSMutableData of 4 bytes against the plain object.
// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_g12_mutable_debug_description_4(_ r: Recorder) {
    let m = nsm(mod256(4))
    r.record("equal_to_plain", m.debugDescription == nsd(mod256(4)).debugDescription)
    r.record("debug_description", m.debugDescription)
}
