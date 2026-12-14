// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_region_clear_override_with_currency(_ r: Recorder) {
    var components = Locale.Components(identifier: "en-US-u-cu-jpy-rg-gbzzzz")
    components.region = nil
    r.record("currency", Locale(components: components).currency?.identifier)
}
