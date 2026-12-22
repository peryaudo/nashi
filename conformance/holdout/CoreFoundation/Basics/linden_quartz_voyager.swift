// SPDX-License-Identifier: Apache-2.0
// The data identifier beside other identifiers.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_linden_quartz_voyager(_ r: Recorder) {
    let data = Data([3, 1]) as CFTypeRef
    r.record("twice", CFGetTypeID(data) == CFGetTypeID(data))
    r.record("same_as_other_data", CFGetTypeID(data) == CFGetTypeID(NSMutableData() as CFTypeRef))
    r.record("same_as_boolean", CFGetTypeID(data) == CFGetTypeID(false as CFTypeRef))
    r.record("boolean_values_alike", CFGetTypeID(true as CFTypeRef) == CFGetTypeID(false as CFTypeRef))
    r.record("number_and_boolean_alike", CFGetTypeID(2 as CFTypeRef) == CFGetTypeID(true as CFTypeRef))
}
