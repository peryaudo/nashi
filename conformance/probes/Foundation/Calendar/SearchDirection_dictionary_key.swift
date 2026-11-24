// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_SearchDirection_dictionary_key(_ r: Recorder) {
    let names: [Calendar.SearchDirection: String] = [.forward: "f", .backward: "b"]
    r.record("forward", names[.forward])
    r.record("backward", names[.backward])
}
