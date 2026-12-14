// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_string_main_defaults(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    r.record("implicitBundle", String(localized: "nashi.fixture.absent", locale: locale))
    r.record("nilBundle", String(localized: "nashi.fixture.absent", defaultValue: "D", bundle: nil, locale: locale))
    r.record("emptyDefault", String(localized: "nashi.fixture.absent", defaultValue: "", locale: locale))
}
