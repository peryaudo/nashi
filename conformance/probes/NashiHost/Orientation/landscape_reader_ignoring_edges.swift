// SPDX-License-Identifier: Apache-2.0
// Host: the probe host lists no orientations of its own and has no delegate override; each
// probe that shows a window records both, as what the host supports.
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Reading: @unchecked Sendable {
    var size: [Double] = []
    var safe: [Double] = []

    func note(_ proxy: GeometryProxy) {
        size = [Double(proxy.size.width), Double(proxy.size.height)]
        let insets = proxy.safeAreaInsets
        safe = [Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)]
    }
}

private struct Reader: View {
    let reading: Reading
    let ignored: Edge.Set

    var body: some View {
        GeometryReader { proxy in
            let _ = reading.note(proxy)
            Color.clear
        }
        .ignoresSafeArea(.all, edges: ignored)
    }
}

@MainActor
private func turn(_ scene: UIWindowScene, to orientation: UIInterfaceOrientation,
                  mask: UIInterfaceOrientationMask) {
    scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { _ in }
    ProbeRunLoop.run(until: { scene.effectiveGeometry.interfaceOrientation == orientation }, timeout: 0.35)
    ProbeRunLoop.run(for: 0.05)
}

// Shows the controller in a window of its own and leaves the scene in portrait afterwards.
@MainActor
private func mounted(_ r: Recorder, _ root: UIViewController, _ use: (UIWindow, UIWindowScene) -> Void) {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    guard let scene = scenes.first else {
        r.record("sceneAvailable", false)
        return
    }
    let original = scene.keyWindow
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let window = UIWindow(windowScene: scene)
    window.rootViewController = root
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.05)
    r.record("hostApplicationMask", Int(UIApplication.shared.supportedInterfaceOrientations(for: window).rawValue))
    defer {
        root.dismiss(animated: false)
        let plain = UIViewController()
        window.rootViewController = plain
        plain.setNeedsUpdateOfSupportedInterfaceOrientations()
        turn(scene, to: .portrait, mask: .portrait)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    use(window, scene)
}

@MainActor
func probe_NashiHost_Orientation_landscape_reader_ignoring_edges(_ r: Recorder) {
    let cases: [(String, Edge.Set)] = [
        ("none", []), ("top", .top), ("leading", .leading), ("bottom", .bottom), ("trailing", .trailing),
    ]
    mounted(r, UIViewController()) { window, scene in
        turn(scene, to: .landscapeRight, mask: .landscapeRight)
        r.record("orientation", scene.effectiveGeometry.interfaceOrientation.rawValue)
        for (name, edges) in cases {
            let reading = Reading()
            window.rootViewController = UIHostingController(rootView: Reader(reading: reading, ignored: edges))
            window.layoutIfNeeded()
            ProbeRunLoop.run(for: 0.04)
            r.record(name + "Size", reading.size, as: reading.size.isEmpty ? .value : .geometry)
            r.record(name + "SafeArea", reading.safe, as: reading.safe.isEmpty ? .value : .geometry)
        }
    }
}
