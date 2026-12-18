// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_extra_file_times(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    record("locale", Locale.current.identifier)
    record("languages", Bundle.main.preferredLocalizations)
      for value in [0, 0.4, 1, 59, 60, 61, 90, 3600, 7200, 86400, 100000, -1] as [Double] {
          let p = Progress.discreteProgress(totalUnitCount: 100)
          p.kind = .file
          p.completedUnitCount = 20
          p.estimatedTimeRemaining = value
          record("text", p.localizedAdditionalDescription)
      }
}
