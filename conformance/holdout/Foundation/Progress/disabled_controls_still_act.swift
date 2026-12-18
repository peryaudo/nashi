// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_disabled_controls_still_act(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    r.record("defaults", [p.isCancellable, p.isPausable])
    p.isCancellable = false; p.isPausable = false
    p.cancel()
    r.record("cancelled", p.isCancelled)
    p.pause()
    r.record("paused", p.isPaused)
    p.resume()
    r.record("resumed", !p.isPaused)
}
