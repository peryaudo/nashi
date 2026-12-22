// SPDX-License-Identifier: Apache-2.0
// U7: the pointer read after the calling function returned and more data was allocated.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_byte_pointer_after_return(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    func make(_ count: Int) -> (CFData, UnsafePointer<UInt8>?) {
        let value = bytes(count, 23) as CFData
        return (value, CFDataGetBytePtr(value))
    }
    for count in [1, 14, 15, 10_000] {
        let (value, pointer) = make(count)
        let others = (0..<64).map { bytes(count, 100 + $0) as CFData }
        let otherPointers = others.map { CFDataGetBytePtr($0) != nil }
        withExtendedLifetime((value, others)) {
            let read = pointer.map { Data(UnsafeBufferPointer(start: $0, count: count)) }
            r.record("unchanged_\(count)", read == bytes(count, 23))
            r.record("others_\(count)", otherPointers.allSatisfy { $0 })
        }
    }
}
