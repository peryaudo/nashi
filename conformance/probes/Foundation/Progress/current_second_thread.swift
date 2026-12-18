// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
private final class ResultBox: @unchecked Sendable { var empty = false }
func probe_Foundation_Progress_current_second_thread(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.becomeCurrent(withPendingUnitCount: 4)
    let other = ResultBox()
    let done = DispatchSemaphore(value: 0)
    Thread.detachNewThread {
        other.empty = Progress.current() == nil
        done.signal()
    }
    let received = done.wait(timeout: .now() + 0.2) == .success
    r.record("received", received)
    if received { r.record("otherEmpty", other.empty) }
    r.record("own", Progress.current() === p)
    p.resignCurrent()
}
