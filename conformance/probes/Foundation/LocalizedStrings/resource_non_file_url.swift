// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_non_file_url(_ r: Recorder) {
    let url = URL(string: "about:blank")!
    let description = LocalizedStringResource.BundleDescription.atURL(url)
    if case .atURL(let storedURL) = description {
        r.record("retainsURL", storedURL == url)
    } else {
        r.record("retainsURL", false)
    }
}
