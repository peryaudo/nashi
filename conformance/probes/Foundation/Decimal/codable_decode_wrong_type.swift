// SPDX-License-Identifier: Apache-2.0
// Decoding a Decimal from a property list string and number (U10).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_codable_decode_wrong_type(_ r: Recorder) {
    func attempt(_ key: String, _ element: String) {
        let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><array>" + element + "</array></plist>"
        do {
            let v = try PropertyListDecoder().decode([Decimal].self, from: Data(xml.utf8))
            r.record(key, v.map { $0.description })
        } catch DecodingError.typeMismatch {
            r.record(key, "typeMismatch")
        } catch DecodingError.keyNotFound {
            r.record(key, "keyNotFound")
        } catch DecodingError.valueNotFound {
            r.record(key, "valueNotFound")
        } catch DecodingError.dataCorrupted {
            r.record(key, "dataCorrupted")
        } catch {
            r.record(key, "other")
        }
    }
    attempt("string", "<string>1.5</string>")
    attempt("real", "<real>1.5</real>")
    attempt("empty_dictionary", "<dict/>")
}
