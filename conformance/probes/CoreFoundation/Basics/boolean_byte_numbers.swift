// SPDX-License-Identifier: Apache-2.0
// U2: one-byte integer numbers of value 1 and 0.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_boolean_byte_numbers(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    r.record("int8_one", isBool(NSNumber(value: Int8(1))))
    r.record("int8_zero", isBool(NSNumber(value: Int8(0))))
    r.record("uint8_one", isBool(NSNumber(value: UInt8(1))))
}
