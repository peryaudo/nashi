// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Key: PreferenceKey {
    static let defaultValue: [Double] = []
    static func reduce(value: inout [Double], nextValue: () -> [Double]) { value = nextValue() }
}

@MainActor
func probe_SwiftUI_ViewCore_geometry_offset_resize(_ r: Recorder) {
    var frames: [[Double]] = []
    var closureCount = 0
    let root = GeometryReader { proxy in
        let _ = { closureCount += 1 }()
        let global = proxy.frame(in: .global)
        let local = proxy.frame(in: CoordinateSpace.local)
        Color.clear.preference(key: Key.self, value: [
            Double(global.minX), Double(global.minY), Double(global.width), Double(global.height),
            Double(local.minX), Double(local.minY), Double(local.width), Double(local.height),
            Double(proxy.size.width), Double(proxy.size.height)
        ])
    }.onPreferenceChange(Key.self) { frames.append($0) }
    let host = UIHostingController(rootView: root)
    let parent = UIViewController()
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    parent.addChild(host)
    host.view.frame = CGRect(x: 20, y: 30, width: 160, height: 190)
    parent.view.addSubview(host.view)
    host.didMove(toParent: parent)
    window.rootViewController = parent
    window.makeKeyAndVisible()
    for (index, size) in [CGSize(width: 160, height: 190), CGSize(width: 210, height: 220)].enumerated() {
        host.view.frame.size = size
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        r.record("frames" + String(index), frames)
        r.record("closureCount" + String(index), closureCount)
        r.snapshotCurrent("tree" + String(index), host.view)
    }
}
