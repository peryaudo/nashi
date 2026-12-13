// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_json(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let zones = [TimeZone(identifier: "Europe/Paris")!, TimeZone(secondsFromGMT: -20700)!, TimeZone(identifier: "JST")!]
    r.record("json", String(data: try! encoder.encode(zones), encoding: .utf8)!)
    r.record("back", try! JSONDecoder().decode([TimeZone].self, from: encoder.encode(zones)).map(\.identifier))
    for (label, json) in [("alias", "[{\"identifier\":\"US/Pacific\"}]"), ("lower", "[{\"identifier\":\"europe/paris\"}]"), ("flagNumber", "[{\"identifier\":\"Europe/Paris\",\"autoupdating\":1}]")] {
        do {
            let decoded = try JSONDecoder().decode([TimeZone].self, from: Data(json.utf8))
            r.record(label, decoded.map(\.identifier))
        } catch DecodingError.dataCorrupted(let context) {
            r.record(label, "dataCorrupted")
            r.record("\(label).path", context.codingPath.map(\.stringValue))
        } catch DecodingError.typeMismatch(_, let context) {
            r.record(label, "typeMismatch")
            r.record("\(label).path", context.codingPath.map(\.stringValue))
        } catch {
            r.record(label, "otherError")
        }
    }
}
