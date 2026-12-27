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
        let exchange = URL(fileURLWithPath: directory)
        // After a relaunch, the requests that an earlier process answered are still there.
        var next = 0
        while FileManager.default.fileExists(atPath: exchange.appendingPathComponent("sample-tree-\(next).json").path) {
            next += 1
        }
        captureRequests(exchange, next: next)
    }
}

@MainActor
private func captureRequests(_ directory: URL, next: Int) {
    let request = directory.appendingPathComponent("sample-request-\(next)")
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    // As in the app-tree capture, the app delegate may own a legacy key window.
    let sceneWindows = scenes.flatMap(\.windows)
    let windows = sceneWindows + UIApplication.shared.windows.filter { window in
        !sceneWindows.contains { $0 === window }
    }
    let rotation = directory.appendingPathComponent("rotation-request.txt")
    if let id = try? String(contentsOf: rotation, encoding: .utf8),
       let window = windows.first(where: \.isKeyWindow) ?? windows.first {
        let size = window.bounds.size
        let sample = directory.appendingPathComponent("rotation-size-\(id).json")
        do {
            let reading = [ProcessInfo.processInfo.systemUptime, Double(size.width), Double(size.height)]
            try JSONEncoder().encode(reading).write(to: sample, options: .atomic)
        } catch {
            fatalError("Scenario window size capture failed: \(error)")
        }
    }
    var index = next
    if FileManager.default.fileExists(atPath: request.path) {
        do {
            let failedWait = directory.appendingPathComponent("failed-wait.txt")
            let diagnostic = FileManager.default.fileExists(atPath: failedWait.path)
            let states = scenes.map { scene -> String in
                switch scene.activationState {
                case .foregroundActive: return "foregroundActive"
                case .foregroundInactive: return "foregroundInactive"
                case .background: return "background"
                case .unattached: return "unattached"
                @unknown default: return "unknown"
                }
            }.sorted()
            let status = "Scene states: \(states); windows: \(windows.count); key window: \(windows.contains(where: \.isKeyWindow))"
            try Data(status.utf8).write(to: directory.appendingPathComponent("sample-scene-\(next).txt"), options: .atomic)
            if let window = windows.first(where: \.isKeyWindow) ?? (diagnostic ? windows.first : nil) {
                let names = try String(contentsOf: Bundle.main.bundleURL.appendingPathComponent("public-classes.txt"),
                                       encoding: .utf8).split(separator: "\n").map(String.init)
                let recorder = Recorder(probeID: "App/Scenario/Step", publicClassNames: Set(names))
                recorder.snapshotCurrent("tree", window)
                if ProcessInfo.processInfo.environment["NASHI_SCENARIO_LOGS"] != nil {
                    let log = try Data(contentsOf: directory.appendingPathComponent("app-stdout.txt"))
                    try log.write(to: directory.appendingPathComponent("sample-log-\(next).txt"), options: .atomic)
                }
                try Data(recorder.resultJSON().utf8).write(
                    to: directory.appendingPathComponent("sample-tree-\(next).json"), options: .atomic)
                index += 1
            }
        } catch {
            fatalError("Scenario capture failed: \(error)")
        }
    }
    let following = index
    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(50)) {
        captureRequests(directory, next: following)
    }
}
