// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_separator(_ r: Recorder) {
    let available: [String] = ["en_GB", "en"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["en-GB"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
