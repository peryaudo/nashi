// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_region_override(_ r: Recorder) {
    var components = Locale.Components(languageCode: "en", languageRegion: "US")
    components.region = "GB"
    r.record("region", Locale(components: components).region?.identifier)
}
