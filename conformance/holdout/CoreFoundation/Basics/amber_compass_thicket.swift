// SPDX-License-Identifier: Apache-2.0
// Length and bytes of odd sizes and of a suffix slice.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_amber_compass_thicket(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    for count in [2, 16, 4097] {
        r.record("count_\(count)", CFDataGetLength(bytes(count, 41) as CFData))
    }
    let value = bytes(100, 17).suffix(9) as CFData
    let pointer: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
    withExtendedLifetime(value) {
        let length = CFDataGetLength(value)
        r.record("suffix_length", length)
        r.record("suffix_bytes", pointer.map { Array(UnsafeBufferPointer(start: $0, count: length)).map(Int.init) })
    }
}
