// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_locale_round_trip(_ r: Recorder) {
    func trip<T: Codable & Equatable>(_ v: T) -> Bool? {
        guard let d = try? JSONEncoder().encode([v]) else { return nil }
        return (try? JSONDecoder().decode([T].self, from: d))?.first == v
    }
    r.record("enUS", trip(Locale(identifier: "en_US")))
    r.record("keyword", trip(Locale(identifier: "en_US@calendar=japanese")))
    r.record("current", trip(Locale.current))
    r.record("autoupdating", trip(Locale.autoupdatingCurrent))
    if let d = try? JSONEncoder().encode([Locale.autoupdatingCurrent]), let back = try? JSONDecoder().decode([Locale].self, from: d).first {
        r.record("autoupdatingAgain", back == Locale.autoupdatingCurrent)
        r.record("autoupdatingIsCurrent", back == Locale.current)
    }
}
