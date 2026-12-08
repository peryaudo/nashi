// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_PropertyListSerialization(_ r: Recorder) {
    let t: NSObject.Type = PropertyListSerialization.self
    _ = t
    r.record("compiled", true)
}
