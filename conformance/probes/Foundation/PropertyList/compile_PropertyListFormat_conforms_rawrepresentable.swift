// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.PropertyListFormat: RawRepresentable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_PropertyListFormat_conforms_rawrepresentable(_ r: Recorder) {
    func requires<T: RawRepresentable>(_: T.Type) {}
    requires(PropertyListSerialization.PropertyListFormat.self)
    r.record("compiled", true)
}
