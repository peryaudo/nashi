// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func mount<V: View>(_ root: V) -> (UIWindow, UIHostingController<V>) {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    return (window, host)
}

@MainActor
private func unmount(_ window: UIWindow) {
    window.isHidden = true
    window.rootViewController = nil
    ProbeRunLoop.turn(3)
}

@MainActor
private func warmUp() {
    let (window, _) = mount(Text("warm"))
    ProbeRunLoop.run(for: 0.05)
    unmount(window)
}

@MainActor
func probe_SwiftUI_TimelineView_oversized_box_content_placement(_ r: Recorder) {
    warmUp()
    let hosted = UIHostingController(rootView: TimelineView(.periodic(from: Date(), by: 60)) { _ in
        Color(UIColor.green).frame(width: 64, height: 36)
    })
    r.record("content size", hosted.sizeThatFits(in: CGSize(width: 250, height: 250)), as: .geometry)
    let stacked = UIHostingController(rootView: TimelineView(.periodic(from: Date(), by: 60)) { _ in
        Color(UIColor.green).frame(width: 64, height: 36)
        Color(UIColor.orange).frame(width: 22, height: 48)
    })
    r.record("two children size", stacked.sizeThatFits(in: CGSize(width: 250, height: 250)), as: .geometry)
}
