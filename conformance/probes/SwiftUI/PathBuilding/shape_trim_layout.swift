// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

@MainActor
func probe_SwiftUI_PathBuilding_shape_trim_layout(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: VStack(spacing: 4) {
        Circle().trim(from: 0, to: 0.5).measured("fixed").frame(width: 120, height: 70)
        Circle().trim(from: 0, to: 0.25).measured("ideal").fixedSize()
        Rectangle().trim(from: 0, to: 0.5).measured("rectangle").frame(width: 90, height: 40)
        Rectangle().trim(from: 0, to: 0.5).measured("rectangleIdeal").fixedSize()
    }.onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("frames", journal.frames, as: .geometry)
}
