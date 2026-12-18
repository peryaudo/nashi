// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_FileOperationKind_decompressingAfterDownloading(_ r: Recorder) {
    let _: Progress.FileOperationKind = Progress.FileOperationKind.decompressingAfterDownloading
    r.record("compiled", true)
}
