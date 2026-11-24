// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_json_decode_object_with_relative_and_base(_ r: Recorder) {
    let text = "[{\"base\":{\"relative\":\"http://example.com/a/b\"},\"relative\":\"c/d\"}]"
    do {
        let back = try JSONDecoder().decode([URL].self, from: Data(text.utf8))
        r.record("outcome", "decoded")
        r.record("absoluteString", back.first?.absoluteString)
    } catch DecodingError.dataCorrupted {
        r.record("outcome", "dataCorrupted")
    } catch DecodingError.typeMismatch {
        r.record("outcome", "typeMismatch")
    } catch DecodingError.keyNotFound {
        r.record("outcome", "keyNotFound")
    } catch DecodingError.valueNotFound {
        r.record("outcome", "valueNotFound")
    } catch {
        r.record("outcome", "otherError")
    }
}
