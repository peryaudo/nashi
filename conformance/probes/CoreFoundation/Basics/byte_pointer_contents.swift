// SPDX-License-Identifier: Apache-2.0
// The bytes read through the pointer are the data's bytes.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_byte_pointer_contents(_ r: Recorder) {
    let value = Data([0, 1, 127, 128, 255]) as CFData
    let pointer: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
    withExtendedLifetime(value) {
        r.record("nil", pointer == nil)
        r.record("bytes", pointer.map { Array(UnsafeBufferPointer(start: $0, count: CFDataGetLength(value))).map(Int.init) })
    }
}
