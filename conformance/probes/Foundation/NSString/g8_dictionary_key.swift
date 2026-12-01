// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g8_dictionary_key(_ r: Recorder) {
    var d: [NSRange: Int] = [:]
    d[NSRange(location: 1, length: 2)] = 7
    r.record("value", d[NSRange(location: 1, length: 2)] ?? -1)
    r.record("missing", d[NSRange(location: 2, length: 1)] == nil)
}
