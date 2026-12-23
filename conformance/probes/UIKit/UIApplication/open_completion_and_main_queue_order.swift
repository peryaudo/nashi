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
func probe_UIKit_UIApplication_open_completion_and_main_queue_order(_ r: Recorder) {
    let log = OpenLog()
    UIApplication.shared.open(URL(string: "nashi-nobody://item/1")!, options: [:]) { _ in
        log.events.append("completion")
    }
    DispatchQueue.main.async { MainActor.assumeIsolated { log.events.append("queued") } }
    ProbeRunLoop.run(until: { log.events.count == 2 }, timeout: 0.8)
    r.record("events", log.events)
}
