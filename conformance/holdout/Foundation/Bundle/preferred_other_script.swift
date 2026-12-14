// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_other_script(_ r: Recorder) {
    let available: [String] = ["zh-Hant", "zh-Hans"]
    r.record("explicit", Bundle.preferredLocalizations(from: available, forPreferences: ["zh-CN"]))
    r.record("current", Bundle.preferredLocalizations(from: available))
    r.record("nilPreferences", Bundle.preferredLocalizations(from: available, forPreferences: nil))
}
