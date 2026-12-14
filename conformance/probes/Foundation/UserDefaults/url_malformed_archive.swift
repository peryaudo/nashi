// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_url_malformed_archive(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.url-malformed-archive")!
    let key = "nashi.defaults.url-malformed-archive.key"
    defer { d.removeObject(forKey: key) }
    d.set(Data([0, 1, 2]), forKey: key)
    r.record("returnedURL", d.url(forKey: key) != nil)
}
