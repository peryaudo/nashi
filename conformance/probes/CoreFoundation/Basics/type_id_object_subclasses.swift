// SPDX-License-Identifier: Apache-2.0
// U10: whether instances of two NSObject subclasses share an identifier.
import Foundation
import CoreFoundation
import ProbeKit

final class TypeIdentityFirstObject: NSObject {}
final class TypeIdentitySecondObject: NSObject {}

func probe_CoreFoundation_Basics_type_id_object_subclasses(_ r: Recorder) {
    let first = TypeIdentityFirstObject()
    let again = TypeIdentityFirstObject()
    let second = TypeIdentitySecondObject()
    r.record("same_class", CFGetTypeID(first) == CFGetTypeID(again))
    r.record("two_subclasses", CFGetTypeID(first) == CFGetTypeID(second))
    r.record("subclass_and_nsobject", CFGetTypeID(first) == CFGetTypeID(NSObject()))
}
