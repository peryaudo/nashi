// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_later_language(_ r: Recorder) {
    r.record("explicit", Bundle.preferredLocalizations(
        from: ["de", "en"], forPreferences: ["ko", "de"]))
}
