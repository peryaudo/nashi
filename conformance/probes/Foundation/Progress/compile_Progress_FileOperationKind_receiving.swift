// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_FileOperationKind_receiving(_ r: Recorder) {
    let _: Progress.FileOperationKind = Progress.FileOperationKind.receiving
    r.record("compiled", true)
}
