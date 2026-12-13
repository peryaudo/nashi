// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_locale_json_other(_ r: Recorder) {
    func json<T: Encodable>(_ v: T) -> String? {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys]
        return (try? e.encode([v])).flatMap { String(data: $0, encoding: .utf8) }
    }
    r.record("fr", json(Locale(identifier: "fr_FR")))
    r.record("zh", json(Locale(identifier: "zh-Hant-HK")))
    r.record("components", json(Locale.Components(identifier: "de_DE@currency=CHF")))
}
