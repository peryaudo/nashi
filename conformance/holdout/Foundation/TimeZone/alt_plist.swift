// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_plist(_ r: Recorder) {
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .xml
    let zones = [TimeZone(secondsFromGMT: -20700)!, TimeZone(identifier: "Europe/Paris")!]
    r.record("xml", String(data: try! encoder.encode(zones), encoding: .utf8)!)
}
