// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_url_string_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.url_string_conversion")!
    let key = "nashi.defaults.url_string_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [String] = ["https://example.com", "/tmp/x", "~/x", "not a url"]
    let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true).absoluteString
    for (index, value) in inputs.enumerated() {
        d.set(value, forKey: key)
        let result = d.url(forKey: key)?.absoluteString
        r.record(String(index), result.map { $0.hasPrefix(home) ? "~/" + String($0.dropFirst(home.count)) : $0 })
    }
}
