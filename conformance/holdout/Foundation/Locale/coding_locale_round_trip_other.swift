// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_locale_round_trip_other(_ r: Recorder) {
    func trip<T: Codable & Equatable>(_ v: T) -> Bool? {
        guard let d = try? JSONEncoder().encode([v]) else { return nil }
        return (try? JSONDecoder().decode([T].self, from: d))?.first == v
    }
    r.record("fr", trip(Locale(identifier: "fr_FR")))
    r.record("zh", trip(Locale(identifier: "zh-Hant-HK")))
    r.record("empty", trip(Locale(identifier: "")))
}
