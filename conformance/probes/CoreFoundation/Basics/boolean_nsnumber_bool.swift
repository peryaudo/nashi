// SPDX-License-Identifier: Apache-2.0
// U2: NSNumber made from a Bool.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_boolean_nsnumber_bool(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    r.record("true", isBool(NSNumber(value: true)))
    r.record("false", isBool(NSNumber(value: false)))
}
