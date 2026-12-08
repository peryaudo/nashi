// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization: CustomStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_conforms_customstringconvertible(_ r: Recorder) {
    func requires<T: CustomStringConvertible>(_: T.Type) {}
    requires(PropertyListSerialization.self)
    r.record("compiled", true)
}
