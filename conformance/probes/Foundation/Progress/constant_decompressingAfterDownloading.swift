// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_constant_decompressingAfterDownloading(_ r: Recorder) {
    r.record("raw", Progress.FileOperationKind.decompressingAfterDownloading.rawValue)
}
