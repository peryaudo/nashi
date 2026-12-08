// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: decoding a range whose location is negative (location -1, length 3): whether it throws, with which kind of error, or what set it gives.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_decode_negative_location(_ r: Recorder) {
    let json = #"{"indexes":[{"location":-1,"length":3}]}"#
    var kind = "none"
    var ranges: [[Int]]? = nil
    do {
        let s = try JSONDecoder().decode(IndexSet.self, from: Data(json.utf8))
        ranges = s.rangeView.map { [$0.lowerBound, $0.upperBound] }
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
    r.record("ranges", ranges)
}
