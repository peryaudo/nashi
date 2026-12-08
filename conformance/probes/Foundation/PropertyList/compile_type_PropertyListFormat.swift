// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.PropertyListFormat: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_PropertyListFormat(_ r: Recorder) {
    let f: PropertyListSerialization.PropertyListFormat = .xml
    _ = f
    r.record("compiled", true)
}
