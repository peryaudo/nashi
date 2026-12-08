// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_formatted_two_digit_year_calendar_republicOfChina(_ r: Recorder) {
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
    formatter.calendar = Calendar(identifier: .republicOfChina)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "UTC")
    formatter.dateFormat = "yy-MM-dd"
    decoder.dateDecodingStrategy = .formatted(formatter)
    let texts: [String] = ["00-06-15", "01-06-15", "49-06-15", "50-06-15", "51-06-15", "99-06-15"]
    for (index, text) in texts.enumerated() {
        let json = (try? JSONEncoder().encode([text])) ?? Data()
        let key = (index < 100 ? (index < 10 ? "00" : "0") : "") + String(index)
        r.record(key, attempt {
            try decoder.decode([Date].self, from: json).map { $0.timeIntervalSince1970 }
        })
    }
}
