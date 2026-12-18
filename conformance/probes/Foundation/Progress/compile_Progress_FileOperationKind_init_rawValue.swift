// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_FileOperationKind_init_rawValue(_ r: Recorder) {
    let _: Progress.FileOperationKind = Progress.FileOperationKind(rawValue: "probe")
    r.record("compiled", true)
}
