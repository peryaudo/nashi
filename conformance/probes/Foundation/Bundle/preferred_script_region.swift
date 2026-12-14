// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_script_region(_ r: Recorder) {
    r.record("explicit", Bundle.preferredLocalizations(
        from: ["zh-Hans", "zh-Hant"], forPreferences: ["zh-Hant-HK"]))
}
