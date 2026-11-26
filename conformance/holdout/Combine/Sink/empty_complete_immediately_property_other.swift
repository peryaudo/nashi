// SPDX-License-Identifier: Apache-2.0
// The completeImmediately property is the value Empty was made with.
// The public set observes the same behavior with other inputs in empty_complete_immediately_property.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_complete_immediately_property_other(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    r.record("true", Empty<[String], Failed>(completeImmediately: true).completeImmediately)
    r.record("false", Empty<[String], Failed>(completeImmediately: false).completeImmediately)
    r.record("false with types", Empty(completeImmediately: false, outputType: [String].self, failureType: Failed.self).completeImmediately)
}
