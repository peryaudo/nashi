// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_region_clear_override(_ r: Recorder) {
    var components = Locale.Components(identifier: "en-US-u-rg-gbzzzz")
    r.record("beforeClearing", Locale(components: components).region?.identifier)
    components.region = nil
    r.record("afterClearing", Locale(components: components).region?.identifier)
}
