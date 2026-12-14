// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_non_file_url(_ r: Recorder) {
    // A single lookup with a URL that cannot address a network host.
    let url = URL(string: "about:blank")!
    let resource = LocalizedStringResource(
        "nashi.fixture.absent", defaultValue: "D", locale: Locale(identifier: "en"), bundle: .atURL(url))
    r.record("value", String(localized: resource))
}
