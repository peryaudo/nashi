// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.PropertyListFormat.xml: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_PropertyListFormat_xml(_ r: Recorder) {
    let f: PropertyListSerialization.PropertyListFormat = PropertyListSerialization.PropertyListFormat.xml
    _ = f
    r.record("compiled", true)
}
