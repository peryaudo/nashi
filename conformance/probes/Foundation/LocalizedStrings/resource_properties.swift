// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_properties(_ r: Recorder) {
    let implicit = LocalizedStringResource("abc")
    let locale = Locale(identifier: "en")
    let explicit = LocalizedStringResource("k", defaultValue: "D", table: "T", locale: locale)
    let literal: LocalizedStringResource = "nashi.fixture.literal"
    for (label, original) in [("implicit", implicit), ("explicit", explicit), ("literal", literal)] {
        var resource = original
        resource.locale = locale
        r.record(label + ".key", resource.key)
        r.record(label + ".table", resource.table)
        r.record(label + ".resolved", String(localized: resource))
        r.record(label + ".default", String(describing: resource.defaultValue))
        switch resource.bundle {
        case .main:
            r.record(label + ".bundleCase", "main")
            r.record(label + ".bundleURLMatchesMain", nil as Bool?)
        case .atURL(let url):
            r.record(label + ".bundleCase", "atURL")
            r.record(label + ".bundleURLMatchesMain", url == Bundle.main.bundleURL)
        case .forClass:
            r.record(label + ".bundleCase", "forClass")
            r.record(label + ".bundleURLMatchesMain", nil as Bool?)
        @unknown default:
            r.record(label + ".bundleCase", "unknown")
            r.record(label + ".bundleURLMatchesMain", nil as Bool?)
        }
    }
}
