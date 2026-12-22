// SPDX-License-Identifier: Apache-2.0
// Objects of one kind answer one identifier; kinds differ.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_type_id_same_kind_objects(_ r: Recorder) {
    let first = "alpha" as CFTypeRef
    let second = "a longer string that is not stored inline" as CFTypeRef
    let number = 42 as CFTypeRef
    r.record("one_object_twice", CFGetTypeID(first) == CFGetTypeID(first))
    r.record("two_strings", CFGetTypeID(first) == CFGetTypeID(second))
    r.record("string_and_number", CFGetTypeID(first) == CFGetTypeID(number))
    r.record("number_and_data", CFGetTypeID(number) == CFGetTypeID(Data([1]) as CFTypeRef))
}
