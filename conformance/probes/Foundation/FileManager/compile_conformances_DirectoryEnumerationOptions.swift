// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_DirectoryEnumerationOptions(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SetAlgebra>(_: T.Type) -> Bool { true }
    r.record("conforms", need(FileManager.DirectoryEnumerationOptions.self))
}
