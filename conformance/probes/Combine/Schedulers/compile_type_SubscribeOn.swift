// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SubscribeOn is a structure generic over a publisher and a scheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_type_SubscribeOn(_ r: Recorder) {
    let publisher: Publishers.SubscribeOn<Just<Int>, ImmediateScheduler> = Publishers.SubscribeOn(upstream: Just(1), scheduler: ImmediateScheduler.shared, options: nil)
    _ = publisher
    r.record("compiles", true)
}
