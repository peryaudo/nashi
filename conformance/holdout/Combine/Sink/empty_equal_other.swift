// SPDX-License-Identifier: Apache-2.0
// Two Empty publishers are equal when their completeImmediately values are.
// The public set observes the same behavior with other inputs in empty_equal.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_equal_other(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let finishing = Empty<String, Failed>()
    let waiting = Empty<String, Failed>(completeImmediately: false)
    r.record("finishing and finishing", finishing == Empty<String, Failed>(completeImmediately: true))
    r.record("waiting and waiting", waiting == Empty<String, Failed>(completeImmediately: false))
    r.record("finishing and waiting", finishing == waiting)
}
