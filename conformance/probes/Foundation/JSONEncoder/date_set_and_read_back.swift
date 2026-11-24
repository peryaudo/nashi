// SPDX-License-Identifier: Apache-2.0
// dateEncodingStrategy returns the case that was assigned.
import Foundation
import ProbeKit

private func name(_ s: JSONEncoder.DateEncodingStrategy) -> String {
    switch s {
    case .deferredToDate: return "deferredToDate"
    case .secondsSince1970: return "secondsSince1970"
    case .millisecondsSince1970: return "millisecondsSince1970"
    case .iso8601: return "iso8601"
    case .formatted: return "formatted"
    case .custom: return "custom"
    @unknown default: return "unknown"
    }
}

func probe_Foundation_JSONEncoder_date_set_and_read_back(_ r: Recorder) {
    let e = JSONEncoder()
    var seen: [String] = []
    e.dateEncodingStrategy = .secondsSince1970
    seen.append(name(e.dateEncodingStrategy))
    e.dateEncodingStrategy = .millisecondsSince1970
    seen.append(name(e.dateEncodingStrategy))
    e.dateEncodingStrategy = .iso8601
    seen.append(name(e.dateEncodingStrategy))
    e.dateEncodingStrategy = .formatted(DateFormatter())
    seen.append(name(e.dateEncodingStrategy))
    e.dateEncodingStrategy = .custom { _, _ in }
    seen.append(name(e.dateEncodingStrategy))
    e.dateEncodingStrategy = .deferredToDate
    seen.append(name(e.dateEncodingStrategy))
    r.record("strategies", seen)
}
