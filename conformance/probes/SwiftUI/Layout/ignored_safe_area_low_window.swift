// SPDX-License-Identifier: Apache-2.0
// The global frame of content that ignores the safe area, in windows lower than 96 points, with
// the safe area insets of the hosting view and of the window.
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
}

private struct Marker: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            return Color.clear
        }
    }
}

@MainActor
func probe_SwiftUI_Layout_ignored_safe_area_low_window(_ r: Recorder) {
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animations) }
    for height in [20, 36, 48, 60, 62, 64, 70, 90] {
        let journal = Journal()
        let root = Color.red
            .frame(width: 40, height: 20)
            .background(Marker(journal: journal, name: "fixed"))
            .frame(width: 240, height: CGFloat(height), alignment: .topLeading)
            .background(Marker(journal: journal, name: "outer"))
            .ignoresSafeArea()
        let host = UIHostingController(rootView: root)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: height))
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
        r.record("frames" + String(height), journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
        for (name, insets) in [("hostInsets", host.view.safeAreaInsets), ("windowInsets", window.safeAreaInsets)] {
            r.record(name + String(height), [insets.top, insets.left, insets.bottom, insets.right], as: .geometry)
        }
        window.isHidden = true
        window.rootViewController = nil
    }
}
