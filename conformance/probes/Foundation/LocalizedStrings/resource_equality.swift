// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_equality(_ r: Recorder) {
    let locale = Locale(identifier: "en")
    let first = LocalizedStringResource("k", defaultValue: "D", table: "T", locale: locale)
    var second = LocalizedStringResource("k", defaultValue: "D", table: "T", locale: locale)
    r.record("same", first == second)
    second.locale = Locale(identifier: "fr")
    r.record("differentLocale", first == second)
    let convertible: any CustomLocalizedStringResourceConvertible = first
    r.record("converted", convertible.localizedStringResource == first)
}
