// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private final class OpenLog {
    var results: [Bool] = []
    var onMain: [Bool] = []
    var events: [String] = []
}

@MainActor
func probe_UIKit_UIApplication_open_unknown_scheme_result(_ r: Recorder) {
    let log = OpenLog()
    UIApplication.shared.open(URL(string: "nashi-nobody://item/1")!, options: [:]) { log.results.append($0) }
    ProbeRunLoop.run(until: { !log.results.isEmpty }, timeout: 0.7)
    ProbeRunLoop.run(for: 0.05)
    r.record("results", log.results)
}
