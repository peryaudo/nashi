// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.PropertyListFormat.openStep: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_PropertyListFormat_openStep(_ r: Recorder) {
    let f: PropertyListSerialization.PropertyListFormat = PropertyListSerialization.PropertyListFormat.openStep
    _ = f
    r.record("compiled", true)
}
