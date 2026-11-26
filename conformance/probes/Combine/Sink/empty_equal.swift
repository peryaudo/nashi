// SPDX-License-Identifier: Apache-2.0
// Two Empty publishers are equal when their completeImmediately values are.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_equal(_ r: Recorder) {
    let finishing = Empty<Int, Never>()
    let waiting = Empty<Int, Never>(completeImmediately: false)
    r.record("finishing and finishing", finishing == Empty<Int, Never>(completeImmediately: true))
    r.record("waiting and waiting", waiting == Empty<Int, Never>(completeImmediately: false))
    r.record("finishing and waiting", finishing == waiting)
}
