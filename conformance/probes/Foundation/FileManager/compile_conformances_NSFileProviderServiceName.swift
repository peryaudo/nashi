// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_NSFileProviderServiceName(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) -> Bool { true }
    r.record("conforms", require(NSFileProviderServiceName.self))
}
