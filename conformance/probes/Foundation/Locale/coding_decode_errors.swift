// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_decode_errors(_ r: Recorder) {
    func describe(_ e: Error) -> String {
        guard let d = e as? DecodingError else { return "other" }
        switch d {
        case .typeMismatch(_, let c): return "typeMismatch:" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        case .valueNotFound(_, let c): return "valueNotFound:" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        case .keyNotFound(let k, let c): return "keyNotFound:" + k.stringValue + ":" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        case .dataCorrupted(let c): return "dataCorrupted:" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        @unknown default: return "unknown"
        }
    }
    func attempt<T: Decodable>(_ t: T.Type, _ json: String) -> String {
        do {
            let v = try JSONDecoder().decode([T].self, from: Data(json.utf8))
            return "ok:\(v.count)"
        } catch { return describe(error) }
    }
    r.record("localeString", attempt(Locale.self, "[\"en_US\"]"))
    r.record("localeEmpty", attempt(Locale.self, "[{}]"))
    r.record("localeNumber", attempt(Locale.self, "[{\"identifier\": 1}]"))
    r.record("localeProper", attempt(Locale.self, "[{\"identifier\": \"en_US\"}]"))
    r.record("weekdayString", attempt(Locale.Weekday.self, "[\"funday\"]"))
    r.record("weekdayNumber", attempt(Locale.Weekday.self, "[1]"))
    r.record("weekdayOutOfRange", attempt(Locale.Weekday.self, "[9]"))
    r.record("hourCycleString", attempt(Locale.HourCycle.self, "[\"h23\"]"))
    r.record("hourCycleNumber", attempt(Locale.HourCycle.self, "[3]"))
    r.record("regionNumber", attempt(Locale.Region.self, "[5]"))
}
