// SPDX-License-Identifier: Apache-2.0
// A4: allKeys and allValues of an empty dictionary: their counts.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_a4_empty_allkeys_allvalues(_ r: Recorder) {
    let d = NSDictionary()
    r.record("keys", d.allKeys.count)
    r.record("values", d.allValues.count)
}
