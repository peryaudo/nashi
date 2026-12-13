// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_FileAttributeType(_ r: Recorder) {
    func need<T: Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) -> Bool { true }
    r.record("conforms", need(FileAttributeType.self))
}
