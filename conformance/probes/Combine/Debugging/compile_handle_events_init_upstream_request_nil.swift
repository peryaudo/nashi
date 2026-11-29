// SPDX-License-Identifier: Apache-2.0
// Compile probe: the initializer of Publishers.HandleEvents builds with upstream and an explicit nil receiveRequest, the other closures left to their defaults, and what the five properties hold (memo item K4).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_handle_events_init_upstream_request_nil(_ r: Recorder) {
    let publisher = Publishers.HandleEvents(upstream: Just(7), receiveRequest: nil)
    r.record("receiveSubscription present", publisher.receiveSubscription != nil)
    r.record("receiveOutput present", publisher.receiveOutput != nil)
    r.record("receiveCompletion present", publisher.receiveCompletion != nil)
    r.record("receiveCancel present", publisher.receiveCancel != nil)
    r.record("receiveRequest present", publisher.receiveRequest != nil)
}
