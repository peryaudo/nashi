// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: <, <=, >, >= of now and now advanced by 37 seconds (memo item T3).
// The public set observes the same behavior with other inputs in time_compare.
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_compare_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    let later = now.advanced(by: .seconds(37))
    r.record("now < later", now < later)
    r.record("later < now", later < now)
    r.record("now <= later", now <= later)
    r.record("now > later", now > later)
    r.record("now >= later", now >= later)
    r.record("now < now", now < now)
}
