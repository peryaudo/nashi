// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_type_Progress_FileOperationKind(_ r: Recorder) {
    let _: Progress.FileOperationKind.Type = Progress.FileOperationKind.self
    r.record("compiled", true)
}
