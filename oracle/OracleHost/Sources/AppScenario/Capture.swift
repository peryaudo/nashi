// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
import UIKit

@_cdecl("nashiStartScenarioCapture")
func nashiStartScenarioCapture() {
    DispatchQueue.main.async {
        guard let directory = ProcessInfo.processInfo.environment["NASHI_SCENARIO_EXCHANGE"] else {
            fatalError("Missing scenario exchange directory")
        }
        captureRequests(URL(fileURLWithPath: directory), next: 0)
    }
}

@MainActor
private func captureRequests(_ directory: URL, next: Int) {
    let request = directory.appendingPathComponent("request-\(next)")
    let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    var index = next
    if FileManager.default.fileExists(atPath: request.path),
       let window = windows.first(where: \.isKeyWindow) {
        do {
            let names = try String(contentsOf: Bundle.main.bundleURL.appendingPathComponent("public-classes.txt"),
                                   encoding: .utf8).split(separator: "\n").map(String.init)
            let recorder = Recorder(probeID: "App/Scenario/Step", publicClassNames: Set(names))
            recorder.snapshotCurrent("tree", window)
            try Data(recorder.resultJSON().utf8).write(
                to: directory.appendingPathComponent("tree-\(next).json"), options: .atomic)
            index += 1
        } catch {
            fatalError("Scenario capture failed: \(error)")
        }
    }
    let following = index
    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(50)) {
        captureRequests(directory, next: following)
    }
}
