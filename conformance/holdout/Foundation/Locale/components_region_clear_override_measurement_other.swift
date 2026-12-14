// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_region_clear_override_measurement_other(_ r: Recorder) {
    var components = Locale.Components(languageCode: "fr", languageRegion: "CA")
    components.region = "US"
    r.record("before", Locale(components: components).measurementSystem.identifier)
    components.region = nil
    r.record("after", Locale(components: components).measurementSystem.identifier)
}
