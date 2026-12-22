// SPDX-License-Identifier: Apache-2.0
// U2: integer and floating numbers of value 1.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_boolean_wide_numbers(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    r.record("int_one", isBool(NSNumber(value: 1)))
    r.record("double_one", isBool(NSNumber(value: 1.0)))
    r.record("swift_int_zero", isBool(0))
}
