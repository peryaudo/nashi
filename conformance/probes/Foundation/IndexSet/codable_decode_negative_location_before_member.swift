// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: decoding location -1 length 3, location 10 length 2: the error kind or the set it gives.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_decode_negative_location_before_member(_ r: Recorder) {
    let json = #"{"indexes":[{"location":-1,"length":3},{"location":10,"length":2}]}"#
    var kind = "none"
    var set = IndexSet()
    do {
        set = try JSONDecoder().decode(IndexSet.self, from: Data(json.utf8))
    } catch DecodingError.typeMismatch {
        kind = "typeMismatch"
    } catch DecodingError.keyNotFound {
        kind = "keyNotFound"
    } catch DecodingError.valueNotFound {
        kind = "valueNotFound"
    } catch DecodingError.dataCorrupted {
        kind = "dataCorrupted"
    } catch {
        kind = "other"
    }
    r.record("error", kind)
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-1, 0, 1, 62, 63].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
