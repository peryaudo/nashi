// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_file_total_description_boundaries(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let operations: [Progress.FileOperationKind?] = [nil, .copying, .downloading, .uploading, .receiving, .decompressingAfterDownloading]
    for (index, operation) in operations.enumerated() {
        for count in [-1, 1000, 12345, 123456] {
            let p = Progress.discreteProgress(totalUnitCount: 100)
            p.kind = .file
            p.completedUnitCount = 25
            p.fileOperationKind = operation
            p.fileTotalCount = count
            r.record("text_" + String(index) + "_" + String(count), p.localizedDescription)
        }
    }
}
