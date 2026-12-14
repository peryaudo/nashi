// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_portuguese_region(_ r: Recorder) {
    let available: [String] = ["pt", "pt-BR"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["pt-PT"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
