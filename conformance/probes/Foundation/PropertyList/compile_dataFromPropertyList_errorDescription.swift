// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.dataFromPropertyList(_:format:errorDescription:) (deprecated): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_dataFromPropertyList_errorDescription(_ r: Recorder) {
    let f: (Any, PropertyListSerialization.PropertyListFormat, UnsafeMutablePointer<NSString?>?) -> Data? = PropertyListSerialization.dataFromPropertyList(_:format:errorDescription:)
    _ = f
    r.record("compiled", true)
}
