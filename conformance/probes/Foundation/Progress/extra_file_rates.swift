// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_extra_file_rates(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    record("locale", Locale.current.identifier)
    record("languages", Bundle.main.preferredLocalizations)
      for value in [0, 1, 2000, 3300000] as [Int] {
          let p = Progress.discreteProgress(totalUnitCount: 100)
          p.kind = .file
          p.completedUnitCount = 20
          p.throughput = value
          record("text", p.localizedAdditionalDescription)
      }
}
