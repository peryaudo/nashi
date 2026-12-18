// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_FileOperationKind_rawValue(_ r: Recorder) {
    let get: (Progress.FileOperationKind) -> String = { $0.rawValue }; _ = get
    r.record("compiled", true)
}
