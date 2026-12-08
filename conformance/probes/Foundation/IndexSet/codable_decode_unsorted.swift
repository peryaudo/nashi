// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: decoding ranges given in descending order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_decode_unsorted(_ r: Recorder) {
    let json = #"{"indexes":[{"location":10,"length":2},{"location":1,"length":2}]}"#
    var threw = false
    var ranges: [[Int]]? = nil
    do {
        let s = try JSONDecoder().decode(IndexSet.self, from: Data(json.utf8))
        ranges = s.rangeView.map { [$0.lowerBound, $0.upperBound] }
    } catch { threw = true }
    r.record("threw", threw)
    r.record("ranges", ranges)
}
