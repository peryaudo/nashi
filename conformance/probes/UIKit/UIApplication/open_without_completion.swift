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
func probe_UIKit_UIApplication_open_without_completion(_ r: Recorder) {
    UIApplication.shared.open(URL(string: "nashi-nobody://item/1")!, options: [:], completionHandler: nil)
    ProbeRunLoop.run(for: 0.2)
    r.record("returned", true)
}
