// SPDX-License-Identifier: Apache-2.0
// A cancellable works as a dictionary key by identity.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_dictionary_key(_ r: Recorder) {
    let first = AnyCancellable {}
    let second = AnyCancellable {}
    var names: [AnyCancellable: String] = [:]
    names[first] = "first"
    names[second] = "second"
    names[first] = "again"
    r.record("count", names.count)
    r.record("first", names[first])
    r.record("second", names[second])
}
