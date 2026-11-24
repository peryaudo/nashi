// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_encode_json_other_dates(_ r: Recorder) {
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
    r.record("year2020", encode(Date(timeIntervalSinceReferenceDate: 613917296.25)))
    r.record("before1970", encode(Date(timeIntervalSince1970: -1.5)))
    r.record("negativeInfinity", encode(Date(timeIntervalSinceReferenceDate: -.infinity)))
    r.record("distantFuture", encode(Date.distantFuture))
}
