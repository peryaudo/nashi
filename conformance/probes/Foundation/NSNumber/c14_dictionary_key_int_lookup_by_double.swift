// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c14_dictionary_key_int_lookup_by_double(_ r: Recorder) {
    var dictionary: [NSNumber: String] = [:]
    dictionary[NSNumber(value: Int(7))] = "seven"
    r.record("lookup", dictionary[NSNumber(value: Double(7.0))])
    r.record("count", dictionary.count)
}
