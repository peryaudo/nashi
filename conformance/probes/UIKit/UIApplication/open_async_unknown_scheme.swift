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
func probe_UIKit_UIApplication_open_async_unknown_scheme(_ r: Recorder) {
    let log = OpenLog()
    let task = Task { @MainActor in
        let result = await UIApplication.shared.open(URL(string: "nashi-nobody://item/1")!)
        log.results.append(result)
    }
    ProbeRunLoop.run(until: { !log.results.isEmpty }, timeout: 0.8)
    task.cancel()
    r.record("results", log.results)
}
