// SPDX-License-Identifier: Apache-2.0
// T2: limitDate(forMode:) for a mode that holds nothing.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_t2_limitDate_empty(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_empty.A")
    let date = RunLoop.current.limitDate(forMode: mode)
    r.record("is_nil", date == nil)
    r.record("is_distant_future", date == Date.distantFuture)
}
