// SPDX-License-Identifier: Apache-2.0
// U5: a slice whose startIndex is not zero.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_length_of_slice(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    let slice = bytes(40, 11)[5..<25]
    r.record("start_index", slice.startIndex)
    let value = slice as CFData
    r.record("length", CFDataGetLength(value))
    let pointer: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
    withExtendedLifetime(value) {
        r.record("first", pointer.map { Int($0[0]) })
        r.record("last", pointer.map { Int($0[19]) })
    }
}
