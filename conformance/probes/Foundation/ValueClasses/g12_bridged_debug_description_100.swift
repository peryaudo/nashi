// G12: debugDescription of a bridged Data of 100 bytes against the plain object.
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

func probe_Foundation_ValueClasses_g12_bridged_debug_description_100(_ r: Recorder) {
    let b = Data(mod256(100))
    let ns = b as NSData
    r.record("equal_to_plain", ns.debugDescription == nsd(mod256(100)).debugDescription)
    r.record("debug_description", ns.debugDescription)
}
