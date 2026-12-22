// SPDX-License-Identifier: Apache-2.0
// A held pointer stays readable beside later allocations.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_maple_tunnel_heron(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    func make(_ count: Int) -> (CFData, UnsafePointer<UInt8>?) {
        let value = NSData(data: bytes(count, 61)) as CFData
        return (value, CFDataGetBytePtr(value))
    }
    for count in [3, 13, 17, 5000] {
        let (value, pointer) = make(count)
        let others = (0..<48).map { bytes(count, 7 + $0) }
        withExtendedLifetime((value, others)) {
            let read = pointer.map { Data(UnsafeBufferPointer(start: $0, count: count)) }
            r.record("unchanged_\(count)", read == bytes(count, 61))
            let again: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
            r.record("same_\(count)", again == pointer)
        }
    }
}
