// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_script(_ r: Recorder) {
    let available: [String] = ["zh-Hans", "zh-Hant"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["zh-TW"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
