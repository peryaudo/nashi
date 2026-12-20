// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Key: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, next in next })
    }
}

private func components(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
func probe_SwiftUI_ViewCore_geometry_unknown_named_space(_ r: Recorder) {
    var frames: [String: [Double]] = [:]
    let view = GeometryReader { proxy in
        let global = proxy.frame(in: CoordinateSpace.global)
        let local = proxy.frame(in: CoordinateSpace.local)
        let unknown = proxy.frame(in: CoordinateSpace.named("unregisteredSpace"))
        Color.clear.preference(key: Key.self, value: [
            "global": components(global), "local": components(local), "unknown": components(unknown)
        ])
    }.onPreferenceChange(Key.self) { frames = $0 }
    let host = UIHostingController(rootView: view)
    let parent = UIViewController()
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    parent.addChild(host)
    host.view.frame = CGRect(x: 20, y: 35, width: 160, height: 190)
    parent.view.addSubview(host.view)
    host.didMove(toParent: parent)
    window.rootViewController = parent
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("frames", frames)
    r.snapshotCurrent("tree", host.view)
}
