// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.propertyList(_:isValidFor:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_propertyList_isValidFor(_ r: Recorder) {
    let f: (Any, PropertyListSerialization.PropertyListFormat) -> Bool = PropertyListSerialization.propertyList(_:isValidFor:)
    _ = f
    r.record("compiled", true)
}
