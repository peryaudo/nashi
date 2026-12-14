// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_url_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.url-missing")!
    r.record("missing", d.url(forKey: "nashi.defaults.url-missing.key") == nil)
}
