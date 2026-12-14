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
        r.record(label + ".bundle", String(describing: resource.bundle))
    }
}
