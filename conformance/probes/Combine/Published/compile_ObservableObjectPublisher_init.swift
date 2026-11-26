// SPDX-License-Identifier: Apache-2.0
// Compile probe: init() of ObservableObjectPublisher takes nothing.
import Combine
import ProbeKit

func probe_Combine_Published_compile_ObservableObjectPublisher_init(_ r: Recorder) {
    let make: () -> ObservableObjectPublisher = ObservableObjectPublisher.init
    _ = make

    r.record("compiles", true)
}
