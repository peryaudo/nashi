// SPDX-License-Identifier: Apache-2.0
// Host: the probe host lists no orientations of its own and has no delegate override; each
// probe that shows a window records both, as what the host supports.
import Foundation
import UIKit
import ProbeKit

private final class Watcher: UIViewController {
    var sizes: [String] = []

    override func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        sizes.append("\(Int(size.width))x\(Int(size.height))")
        super.viewWillTransition(to: size, with: coordinator)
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

// Where the presented controller's view lies in its window, and its own safe area.
@MainActor
private func place(_ r: Recorder, _ key: String, _ controller: UIViewController, _ window: UIWindow) {
    window.layoutIfNeeded()
    guard let view = controller.view, view.window === window else {
        r.record(key + "Shown", false)
        return
    }
    let frame = view.convert(view.bounds, to: window)
    let insets = view.safeAreaInsets
    r.record(key + "Shown", true)
    r.record(key + "Frame", [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)],
             as: .geometry)
    r.record(key + "SafeArea", [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)],
             as: .geometry)
}

@MainActor
func probe_NashiHost_Orientation_transition_size_per_controller(_ r: Recorder) {
    let root = Watcher()
    let child = Watcher()
    let presented = Watcher()
    root.addChild(child)
    root.view.addSubview(child.view)
    child.view.frame = root.view.bounds
    child.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    child.didMove(toParent: root)
    mounted(r, root) { window, scene in
        root.present(presented, animated: false)
        ProbeRunLoop.run(for: 0.1)
        root.sizes = []
        child.sizes = []
        presented.sizes = []
        turn(scene, to: .landscapeRight, mask: .landscapeRight)
        ProbeRunLoop.run(for: 0.1)
        r.record("orientation", scene.effectiveGeometry.interfaceOrientation.rawValue)
        r.record("rootSizes", root.sizes)
        r.record("childSizes", child.sizes)
        r.record("presentedSizes", presented.sizes)
        place(r, "presentedBeforeTurn", presented, window)
        root.dismiss(animated: false)
        ProbeRunLoop.run(for: 0.05)
        let later = UIViewController()
        root.present(later, animated: false)
        ProbeRunLoop.run(for: 0.1)
        place(r, "presentedInLandscape", later, window)
    }
}
