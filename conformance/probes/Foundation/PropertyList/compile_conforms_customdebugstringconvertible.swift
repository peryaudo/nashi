// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization: CustomDebugStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_conforms_customdebugstringconvertible(_ r: Recorder) {
    func requires<T: CustomDebugStringConvertible>(_: T.Type) {}
    requires(PropertyListSerialization.self)
    r.record("compiled", true)
}
