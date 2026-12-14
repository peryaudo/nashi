// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_file_bundle_description(_ r: Recorder) {
    let url = Bundle.main.bundleURL
    let resource = LocalizedStringResource(
        "nashi.fixture.absent", defaultValue: "D", locale: Locale(identifier: "en"), bundle: .atURL(url))
    if case .atURL(let storedURL) = resource.bundle {
        r.record("retainsURL", storedURL == url)
    } else {
        r.record("retainsURL", false)
    }
}
