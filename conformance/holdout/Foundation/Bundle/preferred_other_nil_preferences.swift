// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_other_nil_preferences(_ r: Recorder) {
    let available: [String] = ["ja", "en", "en-US"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: nil))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
