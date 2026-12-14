// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_url_round_trip_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.url_round_trip_variant")!
    let key = "nashi.defaults.url_round_trip_variant.value"
    defer { d.removeObject(forKey: key) }
    let input = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("nashi-alternate")
    d.set(input, forKey: key)
    r.record("isData", d.object(forKey: key) is Data)
    r.record("matchesInput", d.url(forKey: key)?.absoluteString == input.absoluteString)
}
