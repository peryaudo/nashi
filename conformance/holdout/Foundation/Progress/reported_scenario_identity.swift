// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Model: NSObject, ProgressReporting {
    let progress = Progress.discreteProgress(totalUnitCount: 7)
}

func probe_Foundation_Progress_reported_scenario_identity(_ r: Recorder) {
    let model = Model()
    let reporter: any ProgressReporting = model
    reporter.progress.completedUnitCount = 3
    r.record("same", reporter.progress === model.progress)
    r.record("fraction", reporter.progress.fractionCompleted)
}
