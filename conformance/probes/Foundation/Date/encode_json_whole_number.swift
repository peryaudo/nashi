// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_encode_json_whole_number(_ r: Recorder) {
    func encode(_ date: Date) -> String {
        do {
            let data = try JSONEncoder().encode([date])
            return String(data: data, encoding: .utf8) ?? "not UTF-8"
        } catch EncodingError.invalidValue {
            return "invalidValue"
        } catch {
            return "other error"
        }
    }
    r.record("json", encode(Date(timeIntervalSinceReferenceDate: 613917296)))
}
