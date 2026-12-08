// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.writePropertyList(_:to:format:options:error:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_writePropertyList_to_stream(_ r: Recorder) {
    let f: (Any, OutputStream, PropertyListSerialization.PropertyListFormat, PropertyListSerialization.WriteOptions, NSErrorPointer) -> Int = PropertyListSerialization.writePropertyList(_:to:format:options:error:)
    _ = f
    r.record("compiled", true)
}
