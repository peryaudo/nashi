// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_other_no_match(_ r: Recorder) {
    let available: [String] = ["de", "it"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["ko"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
