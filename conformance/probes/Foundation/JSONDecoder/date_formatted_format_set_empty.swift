// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_formatted_format_set_empty(_ r: Recorder) {
    func attempt(_ body: () throws -> Any) -> Any {
        func path(_ context: DecodingError.Context) -> String {
            "[" + context.codingPath.map { $0.stringValue }.joined(separator: "/") + "]"
        }
        do {
            return try body()
        } catch DecodingError.keyNotFound(let key, let context) {
            return "keyNotFound " + key.stringValue + " " + path(context)
        } catch DecodingError.typeMismatch(let type, let context) {
            return "typeMismatch " + String(describing: type) + " " + path(context)
        } catch DecodingError.valueNotFound(let type, let context) {
            return "valueNotFound " + String(describing: type) + " " + path(context)
        } catch DecodingError.dataCorrupted(let context) {
            return "dataCorrupted " + path(context)
        } catch {
            return "other error " + String(describing: type(of: error))
        }
    }
    let decoder = JSONDecoder()
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "Asia/Tokyo")
    formatter.dateFormat = "yyyy"
    formatter.dateFormat = ""
    decoder.dateDecodingStrategy = .formatted(formatter)
    r.record("dateFormat", formatter.dateFormat ?? "nil")
    let texts = ["", "2024", " "]
    for (index, text) in texts.enumerated() {
        let json = "[\"" + text + "\"]"
        let key = (index < 10 ? "0" : "") + String(index) + " " + text
        r.record(key, attempt {
            try decoder.decode([Date].self, from: Data(json.utf8)).map { $0.timeIntervalSince1970 }
        })
    }
}
