// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_alternate_region(_ r: Recorder) {
    let available: [String] = ["en", "en-GB"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["en-AU"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
