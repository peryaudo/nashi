// SPDX-License-Identifier: Apache-2.0
// The pointer and length of the data a CGDataProvider holds.
import Foundation
import CoreFoundation
import CoreGraphics
import ProbeKit

func probe_CoreFoundation_Basics_byte_pointer_of_provider_data(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    let provider = CGDataProvider(data: bytes(32, 2) as CFData)!
    let value = provider.data!
    let pointer: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
    withExtendedLifetime(value) {
        r.record("length", CFDataGetLength(value))
        r.record("bytes", pointer.map { Array(UnsafeBufferPointer(start: $0, count: 32)).map(Int.init) })
        r.record("is_data", CFGetTypeID(value as CFTypeRef) == CFDataGetTypeID())
    }
}
