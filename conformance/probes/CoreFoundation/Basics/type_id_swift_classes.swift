// SPDX-License-Identifier: Apache-2.0
// U11: identifiers of instances of Swift classes that do not descend from NSObject.
import Foundation
import CoreFoundation
import ProbeKit

final class TypeIdentityFirstSwiftClass {}
final class TypeIdentitySecondSwiftClass {}

func probe_CoreFoundation_Basics_type_id_swift_classes(_ r: Recorder) {
    let first = TypeIdentityFirstSwiftClass()
    let again = TypeIdentityFirstSwiftClass()
    let second = TypeIdentitySecondSwiftClass()
    r.record("same_class", CFGetTypeID(first) == CFGetTypeID(again))
    r.record("two_classes", CFGetTypeID(first) == CFGetTypeID(second))
    r.record("swift_class_and_nsobject", CFGetTypeID(first) == CFGetTypeID(NSObject()))
}
