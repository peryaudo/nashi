// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReceiveOn is a structure generic over a publisher and a scheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_type_ReceiveOn(_ r: Recorder) {
    let publisher: Publishers.ReceiveOn<Just<Int>, ImmediateScheduler> = Publishers.ReceiveOn(upstream: Just(1), scheduler: ImmediateScheduler.shared, options: nil)
    _ = publisher
    r.record("compiles", true)
}
