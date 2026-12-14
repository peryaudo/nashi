// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_no_match_without_english(_ r: Recorder) {
    r.record("explicit", Bundle.preferredLocalizations(
        from: ["fr", "de"], forPreferences: ["ja"]))
}
