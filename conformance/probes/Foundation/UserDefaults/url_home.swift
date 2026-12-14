// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_url_home(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.url_home")!
    let key = "nashi.defaults.url_home.value"
    defer { d.removeObject(forKey: key) }
    let input = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("nashi-url")
    d.set(input, forKey: key)
    let stored = d.object(forKey: key)
    let archive = stored as? Data
    r.record("isData", archive != nil)
    r.record("header", archive.map { Array($0.prefix(8)) })
    r.record("containsTilde", archive.map { $0.range(of: Data([126])) != nil })
    r.record("isString", stored is String)
    let result = d.url(forKey: key)
    r.record("exists", result != nil)
    r.record("matchesInput", result?.absoluteString == input.absoluteString)
}
