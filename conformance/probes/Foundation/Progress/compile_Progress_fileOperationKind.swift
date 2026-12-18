// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_fileOperationKind(_ r: Recorder) {
    let get: (Progress) -> Progress.FileOperationKind? = { $0.fileOperationKind }; _ = get
    let set: (Progress, Progress.FileOperationKind?) -> Void = { $0.fileOperationKind = $1 }; _ = set
    r.record("compiled", true)
}
