// SPDX-License-Identifier: Apache-2.0
// Compile probe: send() of ObservableObjectPublisher takes nothing and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Published_compile_ObservableObjectPublisher_send(_ r: Recorder) {
    let send: (ObservableObjectPublisher) -> () -> Void = ObservableObjectPublisher.send
    _ = send

    r.record("compiles", true)
}
