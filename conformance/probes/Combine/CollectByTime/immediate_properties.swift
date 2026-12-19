// SPDX-License-Identifier: Apache-2.0
// I3: stop one step before subscribing with ImmediateScheduler.
import Combine
import ProbeKit

func probe_Combine_CollectByTime_immediate_properties(_ r: Recorder) {
    let subject = PassthroughSubject<Int, Never>()
    let publisher = subject.collect(.byTime(ImmediateScheduler.shared, 1))
    r.record("sameUpstream", publisher.upstream === subject)
    switch publisher.strategy {
    case .byTime(_, let stride):
        r.record("interval", stride == 1)
    case .byTimeOrCount:
        r.record("interval", false)
    @unknown default:
        r.record("interval", false)
    }
    r.record("nilOptions", publisher.options == nil)
}
