// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.propertyListFromData(_:mutabilityOption:format:errorDescription:) (deprecated): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_propertyListFromData_errorDescription(_ r: Recorder) {
    let f: (Data, PropertyListSerialization.MutabilityOptions, UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?, UnsafeMutablePointer<NSString?>?) -> Any? = PropertyListSerialization.propertyListFromData(_:mutabilityOption:format:errorDescription:)
    _ = f
    let g: (Data) -> Any? = { PropertyListSerialization.propertyListFromData($0, format: nil, errorDescription: nil) }
    _ = g
    r.record("compiled", true)
}
