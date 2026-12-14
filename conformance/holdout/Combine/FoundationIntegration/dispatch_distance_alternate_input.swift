// SPDX-License-Identifier: Apache-2.0
// Spec memo D2.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_distance_alternate_input(_ r: Recorder) {
    typealias Time = DispatchQueue.SchedulerTimeType
    let a = Time(DispatchTime(uptimeNanoseconds: 4_000_000_000))
    let b = Time(DispatchTime(uptimeNanoseconds: 9_000_000_000))
    let forward = a.distance(to: b)
    r.record("forward", forward.magnitude)
    r.record("reverse", b.distance(to: a).magnitude)
    r.record("interval", forward.timeInterval == .nanoseconds(5_000_000_000))
}
