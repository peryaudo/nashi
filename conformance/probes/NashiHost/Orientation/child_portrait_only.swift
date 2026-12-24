// SPDX-License-Identifier: Apache-2.0
// Host: the probe host lists no orientations of its own and has no delegate override; each
// probe that shows a window records both, as what the host supports.
import Foundation
import UIKit
import ProbeKit

private func values(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}

private final class Controller: UIViewController {
    var mask: UIInterfaceOrientationMask = .allButUpsideDown
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { mask }
}

private final class Errors: @unchecked Sendable {
    var domain: String?
    var code: Int?
    var calls = 0
}

@MainActor
private func request(_ scene: UIWindowScene, _ mask: UIInterfaceOrientationMask, _ errors: Errors) {
    scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { error in
        let error = error as NSError
        errors.domain = error.domain
        errors.code = error.code
        errors.calls += 1
    }
}

@MainActor
private func observe(_ r: Recorder, _ phase: String, _ window: UIWindow, _ scene: UIWindowScene, _ errors: Errors) {
    r.record(phase + "Orientation", scene.effectiveGeometry.interfaceOrientation.rawValue)
    r.record(phase + "Screen", values(window.screen.bounds), as: .geometry)
    r.record(phase + "HandlerCalls", errors.calls)
    r.record(phase + "ErrorDomain", errors.domain ?? "none")
    r.record(phase + "ErrorCode", errors.code ?? 0)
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
func probe_NashiHost_Orientation_child_portrait_only(_ r: Recorder) {
    let root = Controller()
    let child = Controller()
    child.mask = .portrait
    root.addChild(child)
    root.view.addSubview(child.view)
    child.didMove(toParent: root)
    let errors = Errors()
    mounted(r, root) { window, scene in
        turn(scene, to: .portrait, mask: .portrait)
        observe(r, "before", window, scene, errors)
        request(scene, .landscapeRight, errors)
        observe(r, "atReturn", window, scene, errors)
        ProbeRunLoop.run(until: { scene.effectiveGeometry.interfaceOrientation == .landscapeRight }, timeout: 0.3)
        ProbeRunLoop.run(for: 0.05)
        observe(r, "afterWait", window, scene, errors)
    }
}
