// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.MutabilityOptions: Equatable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_MutabilityOptions_conforms_equatable(_ r: Recorder) {
    func requires<T: Equatable>(_: T.Type) {}
    requires(PropertyListSerialization.MutabilityOptions.self)
    r.record("compiled", true)
}
