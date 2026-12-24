// SPDX-License-Identifier: Apache-2.0
// Host: the probe host lists no orientations of its own and has no delegate override; each
// probe that shows a window records both, as what the host supports.
import Foundation
import UIKit
import ProbeKit

private func values(_ insets: UIEdgeInsets) -> [Double] {
    [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

private func values(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}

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
func probe_NashiHost_Orientation_boxes_along_borders_after_leftward_turn(_ r: Recorder) {
    let controller = Controller()
    mounted(r, controller) { window, scene in
        turn(scene, to: .landscapeLeft, mask: .landscapeLeft)
        window.layoutIfNeeded()
        let width = controller.view.bounds.width
        let height = controller.view.bounds.height
        let side: CGFloat = 60
        var views: [(String, UIView)] = []
        for d in [-35, 5, 20, 60] {
            let distance = CGFloat(d)
            let far = width - side - distance
            let low = height - side - distance
            let midX = (width - side) / 2
            let midY = (height - side) / 2
            let places: [(String, CGFloat, CGFloat)] = [
                ("top", midX, distance), ("bottom", midX, low), ("left", distance, midY), ("right", far, midY),
                ("topLeft", distance, distance), ("topRight", far, distance),
                ("bottomLeft", distance, low), ("bottomRight", far, low),
            ]
            for (place, x, y) in places {
                let view = UIView(frame: CGRect(x: x, y: y, width: side, height: side))
                controller.view.addSubview(view)
                views.append((place + "_" + String(d), view))
            }
        }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        var found: [String: [Double]] = [:]
        for (key, view) in views { found[key] = values(view.safeAreaInsets) }
        r.record("orientation", scene.effectiveGeometry.interfaceOrientation.rawValue)
        r.record("bounds", values(controller.view.bounds), as: .geometry)
        r.record("subviewSafeAreas", found, as: .geometry)
    }
}
