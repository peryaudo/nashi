// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_other_exact_region(_ r: Recorder) {
    let available: [String] = ["es", "es-MX"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["es-MX"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
