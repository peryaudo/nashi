// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_dictionary_key(_ r: Recorder) {
    var names: [Date: String] = [:]
    names[Date(timeIntervalSinceReferenceDate: 0)] = "reference"
    names[Date(timeIntervalSince1970: 0)] = "epoch"
    r.record("count", names.count)
    r.record("lookupByOtherInit", names[Date(timeIntervalSince1970: 978307200)])
    r.record("missing", names[Date(timeIntervalSinceReferenceDate: 1)])
}
