// SPDX-License-Identifier: Apache-2.0
// The completeImmediately property tells a list of Empty publishers apart.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_count_by_complete_immediately(_ r: Recorder) {
    let list = [Empty<Int, Never>(), Empty<Int, Never>(completeImmediately: false), Empty<Int, Never>(completeImmediately: true)]
    r.record("flags", list.map { $0.completeImmediately })
}
