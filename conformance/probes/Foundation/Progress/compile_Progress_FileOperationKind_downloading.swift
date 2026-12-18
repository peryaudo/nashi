// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_FileOperationKind_downloading(_ r: Recorder) {
    let _: Progress.FileOperationKind = Progress.FileOperationKind.downloading
    r.record("compiled", true)
}
