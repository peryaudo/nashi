// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_locale_azerbaijani(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let az = Locale(identifier: "az_AZ")
    r.record("plainI", sc("I".folding(options: .caseInsensitive, locale: az)))
    r.record("dotted", sc("\u{130}".folding(options: .caseInsensitive, locale: az)))
    r.record("language", sc("I\u{130}".folding(options: .caseInsensitive, locale: Locale(identifier: "az"))))
    r.record("latinScript", sc("I".folding(options: .caseInsensitive, locale: Locale(identifier: "az_Latn_AZ"))))
}
