// SPDX-License-Identifier: Apache-2.0
// Spec memo D20.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_compare(_ r: Recorder) {
    typealias Time = DispatchQueue.SchedulerTimeType
    let a = Time(DispatchTime(uptimeNanoseconds: 1_000_000_000))
    let b = Time(DispatchTime(uptimeNanoseconds: 2_000_000_000))
    let copy = Time(a.dispatchTime)
    r.record("forward", a < b)
    r.record("reverse", b < a)
    r.record("equal", copy == a)
    r.record("equal hashes", copy.hashValue == a.hashValue)
}
