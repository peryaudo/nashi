// SPDX-License-Identifier: Apache-2.0
// U2: Swift Boolean values as CFTypeRef.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_boolean_swift_literals(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    r.record("true", isBool(true))
    r.record("false", isBool(false))
}
