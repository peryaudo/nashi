// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.PropertyKey: RawRepresentable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_PropertyKey_conforms_rawrepresentable(_ r: Recorder) {
    func requires<T: RawRepresentable>(_: T.Type) where T.RawValue == String {}
    requires(Stream.PropertyKey.self)
    r.record("compiled", true)
}
