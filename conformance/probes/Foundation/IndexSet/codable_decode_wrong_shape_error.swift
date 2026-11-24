// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: which kind of error a decode from JSON of another shape
// throws.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_decode_wrong_shape_error(_ r: Recorder) {
    let data = Data("[1, 2, 3]".utf8)
    var kind = "none"
    do {
        _ = try JSONDecoder().decode(IndexSet.self, from: data)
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
    r.record("kind", kind)
}
