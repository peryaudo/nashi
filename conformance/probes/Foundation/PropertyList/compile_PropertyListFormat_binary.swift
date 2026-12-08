// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.PropertyListFormat.binary: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_PropertyListFormat_binary(_ r: Recorder) {
    let f: PropertyListSerialization.PropertyListFormat = PropertyListSerialization.PropertyListFormat.binary
    _ = f
    r.record("compiled", true)
}
