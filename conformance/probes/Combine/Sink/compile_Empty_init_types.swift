// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(completeImmediately:outputType:failureType:) takes a Boolean that has a default and the two types.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Empty_init_types(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let make: (Bool, Int.Type, Failed.Type) -> Empty<Int, Failed> = Empty<Int, Failed>.init(completeImmediately:outputType:failureType:)
    let withDefault: () -> Empty<Int, Failed> = { Empty(outputType: Int.self, failureType: Failed.self) }
    _ = (make, withDefault)
    r.record("compiles", true)
}
