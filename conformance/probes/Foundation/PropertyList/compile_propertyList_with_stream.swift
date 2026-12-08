// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.propertyList(with:options:format:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_propertyList_with_stream(_ r: Recorder) {
    let f: (InputStream, PropertyListSerialization.ReadOptions, UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?) throws -> Any = PropertyListSerialization.propertyList(with:options:format:)
    _ = f
    let g: (InputStream) throws -> Any = { try PropertyListSerialization.propertyList(with: $0, format: nil) }
    _ = g
    r.record("compiled", true)
}
