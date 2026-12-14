// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_second_language(_ r: Recorder) {
    r.record("explicit", Bundle.preferredLocalizations(
        from: ["fr", "en"], forPreferences: ["ja", "fr"]))
}
