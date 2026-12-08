// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_formatted_day_past_month_end_gregorian(_ r: Recorder) {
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
    formatter.dateFormat = "yyyy-MM-dd"
    decoder.dateDecodingStrategy = .formatted(formatter)
    let texts: [String] = ["2001-04-30", "2001-04-31", "2001-02-28", "2001-02-29", "2001-02-30", "2001-02-31", "2000-02-29", "2000-02-30", "2001-12-31"]
    for (index, text) in texts.enumerated() {
        let json = (try? JSONEncoder().encode([text])) ?? Data()
        r.record(String(index), attempt {
            try decoder.decode([Date].self, from: json).map { $0.timeIntervalSince1970 }
        })
    }
}
