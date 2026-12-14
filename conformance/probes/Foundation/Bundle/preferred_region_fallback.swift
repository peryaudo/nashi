// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_region_fallback(_ r: Recorder) {
    let available: [String] = ["fr", "fr-CA"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["fr-FR"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
