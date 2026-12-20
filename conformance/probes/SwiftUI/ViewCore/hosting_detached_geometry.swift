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
func probe_SwiftUI_ViewCore_hosting_detached_geometry(_ r: Recorder) {
    var frames: [Double] = []
    let root = GeometryReader { proxy in
        let global = proxy.frame(in: .global)
        Color.clear.preference(key: Key.self, value: [Double(global.minX), Double(global.minY), Double(global.width), Double(global.height)])
    }.onPreferenceChange(Key.self) { frames = $0 }
    let host = UIHostingController(rootView: root)
    host.view.frame = CGRect(x: 20, y: 30, width: 180, height: 240)
    host.view.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("frames", frames)
    r.snapshotCurrent("tree", host.view)
}
