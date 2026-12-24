// SPDX-License-Identifier: Apache-2.0
// Host: the probe host lists no orientations of its own and has no delegate override; each
// probe that shows a window records both, as what the host supports.
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Controller: UIViewController {
    var mask: UIInterfaceOrientationMask = .allButUpsideDown
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { mask }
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
func probe_NashiHost_Orientation_default_supported_orientations(_ r: Recorder) {
    let plain = UIViewController()
    let limited = Controller()
    limited.mask = .portrait
    let navigation = UINavigationController(rootViewController: limited)
    let hosting = UIHostingController(rootView: Color.clear)
    mounted(r, plain) { window, _ in
        r.record("plain", Int(plain.supportedInterfaceOrientations.rawValue))
        r.record("navigationAroundPortrait", Int(navigation.supportedInterfaceOrientations.rawValue))
        r.record("hosting", Int(hosting.supportedInterfaceOrientations.rawValue))
        let presented = UIViewController()
        plain.present(presented, animated: false)
        ProbeRunLoop.run(for: 0.1)
        r.record("presented", Int(presented.supportedInterfaceOrientations.rawValue))
        r.record("applicationWhilePresenting",
                 Int(UIApplication.shared.supportedInterfaceOrientations(for: window).rawValue))
        r.record("applicationWithoutWindow",
                 Int(UIApplication.shared.supportedInterfaceOrientations(for: nil).rawValue))
    }
}
