// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_formatted_day_past_month_end_two_digit_year(_ r: Recorder) {
    func attempt(_ body: () throws -> Any) -> Any {
        do {
            return try body()
        } catch DecodingError.dataCorrupted(let context) {
            return "dataCorrupted [" + context.codingPath.map { $0.stringValue }.joined(separator: "/") + "]"
        } catch {
            return "other error " + String(describing: type(of: error))
        }
    }
    let decoder = JSONDecoder()
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "UTC")
    formatter.dateFormat = "yy-MM-dd"
    decoder.dateDecodingStrategy = .formatted(formatter)
    let texts: [String] = ["50-04-31", "50-02-30", "49-04-31", "49-02-30", "99-04-31", "50-04-32", "50-04-00"]
    for (index, text) in texts.enumerated() {
        let json = (try? JSONEncoder().encode([text])) ?? Data()
        r.record(String(index), attempt {
            try decoder.decode([Date].self, from: json).map { $0.timeIntervalSince1970 }
        })
    }
}
