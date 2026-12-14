// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_NSFileManagerUploadLocalVersionConflictPolicy(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func require<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) -> Bool { true }
        r.record("conforms", require(NSFileManagerUploadLocalVersionConflictPolicy.self))
    }
}
