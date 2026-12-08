// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.propertyList(from:options:format:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_propertyList_from_data(_ r: Recorder) {
    let f: (Data, PropertyListSerialization.ReadOptions, UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?) throws -> Any = PropertyListSerialization.propertyList(from:options:format:)
    _ = f
    let g: (Data) throws -> Any = { try PropertyListSerialization.propertyList(from: $0, format: nil) }
    _ = g
    r.record("compiled", true)
}
