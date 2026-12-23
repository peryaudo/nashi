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
func probe_UIKit_UIApplication_open_unknown_scheme_delivery(_ r: Recorder) {
    let log = OpenLog()
    UIApplication.shared.open(URL(string: "nashi-nobody://item/1")!, options: [:]) { _ in
        log.onMain.append(Thread.isMainThread)
    }
    r.record("calledBeforeReturn", !log.onMain.isEmpty)
    ProbeRunLoop.run(until: { !log.onMain.isEmpty }, timeout: 0.8)
    r.record("onMain", log.onMain)
}
