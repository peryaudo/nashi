// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_exact(_ r: Recorder) {
    let available: [String] = ["en", "fr", "de"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["fr"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
