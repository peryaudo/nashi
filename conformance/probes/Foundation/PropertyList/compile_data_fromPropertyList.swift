// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.data(fromPropertyList:format:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_data_fromPropertyList(_ r: Recorder) {
    let f: (Any, PropertyListSerialization.PropertyListFormat, PropertyListSerialization.WriteOptions) throws -> Data = PropertyListSerialization.data(fromPropertyList:format:options:)
    _ = f
    r.record("compiled", true)
}
