// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization: CVarArg: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_conforms_cvararg(_ r: Recorder) {
    func requires<T: CVarArg>(_: T.Type) {}
    requires(PropertyListSerialization.self)
    r.record("compiled", true)
}
