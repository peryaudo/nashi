// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_perform_throw(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
     enum Failure: Error { case example }
    do {
        let _: Int = try p.performAsCurrent(withPendingUnitCount: 4) {
         r.record("inside", Progress.current() === p)
         throw Failure.example
     }
     } catch { r.record("caught", true) }
     r.record("after", Progress.current() == nil)
     r.record("completed", p.completedUnitCount)
     r.record("fraction", p.fractionCompleted)
}
