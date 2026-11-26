// SPDX-License-Identifier: Apache-2.0
// The completeImmediately property is the value Empty was made with.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_complete_immediately_property(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    r.record("true", Empty<Int, Failed>(completeImmediately: true).completeImmediately)
    r.record("false", Empty<Int, Failed>(completeImmediately: false).completeImmediately)
    r.record("false with types", Empty(completeImmediately: false, outputType: Int.self, failureType: Failed.self).completeImmediately)
}
