// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_VolumeEnumerationOptions(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) -> Bool { true }
    r.record("conforms", require(FileManager.VolumeEnumerationOptions.self))
}
