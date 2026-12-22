// SPDX-License-Identifier: Apache-2.0
// U7: two calls on one held value.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_byte_pointer_same_address(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    for count in [1, 14, 15, 10_000] {
        let value = bytes(count, 5) as CFData
        let first: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
        let second: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
        withExtendedLifetime(value) {
            r.record("count_\(count)", first == second)
        }
    }
}
