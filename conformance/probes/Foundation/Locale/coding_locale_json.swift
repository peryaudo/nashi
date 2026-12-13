// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_locale_json(_ r: Recorder) {
    func json<T: Encodable>(_ v: T) -> String? {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys]
        return (try? e.encode([v])).flatMap { String(data: $0, encoding: .utf8) }
    }
    r.record("enUS", json(Locale(identifier: "en_US")))
    r.record("hyphen", json(Locale(identifier: "en-US")))
    r.record("keyword", json(Locale(identifier: "en_US@calendar=japanese")))
    r.record("empty", json(Locale(identifier: "")))
    var c = Locale.Components(identifier: "en_US")
    c.firstDayOfWeek = .monday
    r.record("fromComponents", json(Locale(components: c)))
    r.record("current", json(Locale.current))
    r.record("autoupdating", json(Locale.autoupdatingCurrent))
}
