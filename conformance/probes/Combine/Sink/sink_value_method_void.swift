// SPDX-License-Identifier: Apache-2.0
// sink(receiveValue:) on a Just of Void runs the closure once.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_value_method_void(_ r: Recorder) {
    var count = 0
    let cancellable = Just<Void>(()).sink(receiveValue: { _ in count += 1 })
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
