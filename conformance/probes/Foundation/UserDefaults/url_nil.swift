// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_url_nil(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.url_nil")!
    let key = "nashi.defaults.url_nil.value"
    defer { d.removeObject(forKey: key) }
    d.set(URL(fileURLWithPath: "/tmp/nashi-defaults"), forKey: key)
    d.set(nil as URL?, forKey: key)
    r.record("objectRemoved", d.object(forKey: key) == nil)
    r.record("urlRemoved", d.url(forKey: key) == nil)
}
