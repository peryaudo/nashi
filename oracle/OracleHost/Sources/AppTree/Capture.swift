// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
import UIKit

@_cdecl("nashiStartAppTreeCapture")
func nashiStartAppTreeCapture() {
    DispatchQueue.main.async {
        captureKeyWindow()
    }
}

@MainActor
private func captureKeyWindow() {
    let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    guard let window = (windows + UIApplication.shared.windows).first(where: \.isKeyWindow) else {
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(50)) {
            captureKeyWindow()
        }
        return
    }
    do {
        let classesURL = Bundle.main.bundleURL.appendingPathComponent("public-classes.txt")
        let names = try String(contentsOf: classesURL, encoding: .utf8).split(separator: "\n").map(String.init)
        let recorder = Recorder(probeID: "App/Tree/KeyWindow", publicClassNames: Set(names))
        recorder.snapshotCurrent("tree", window)
        let url = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("tmp/nashi-app-tree.json")
        try Data(recorder.resultJSON().utf8).write(to: url, options: .atomic)
    } catch {
        fatalError("app-tree capture failed: \(error)")
    }
}
