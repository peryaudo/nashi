// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_file_description_decompressingAfterDownloading(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    record("locale", Locale.current.identifier)
    record("languages", Bundle.main.preferredLocalizations)
     for total: Int64 in [100, -1] {
         for done: Int64 in (total == 100 ? [25, 100] : [0]) {
             for count: Int? in [nil, 0, 1, 2, 10] {
                 for hasURL in [false, true] {
                     let p = Progress.discreteProgress(totalUnitCount: total)
                     p.completedUnitCount = done
                     p.kind = .file
                     p.fileOperationKind = .decompressingAfterDownloading
                     p.fileTotalCount = count
                     if hasURL { p.fileURL = URL(string: "file:///example/My%20File.txt") }
                     record("text", p.localizedDescription)
                 }
             }
         }
     }
}
