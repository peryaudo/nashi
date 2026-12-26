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
private func switches(_ view: UIView) -> [UISwitch] {
    if let control = view as? UISwitch { return [control] }
    return view.subviews.flatMap(switches)
}

@MainActor
private func reachesSwitch(_ root: UIView, _ point: CGPoint, _ control: UISwitch) -> Bool {
    root.hitTest(point, with: nil)?.isDescendant(of: control) ?? false
}

@MainActor
func probe_SwiftUI_ViewBlur_blurred_control_frame_and_hit(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: VStack(spacing: 40) {
        Button {} label: { Text("Press").frame(width: 100, height: 40) }
            .blur(radius: 8).measured("blurredButton")
        Toggle("Plain", isOn: .constant(false)).frame(width: 160).measured("plainSwitch")
        Toggle("Blurred", isOn: .constant(false)).frame(width: 160).blur(radius: 4).measured("blurredSwitch")
    }
    .frame(width: 320, height: 320)
    .ignoresSafeArea()
    .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 320))
    window.overrideUserInterfaceStyle = .light
    window.rootViewController = host
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()

    r.record("frames", journal.frames, as: .geometry)
    let found = switches(host.view).sorted {
        $0.convert($0.bounds, to: host.view).minY < $1.convert($1.bounds, to: host.view).minY
    }
    r.record("switchCount", found.count)
    // For each switch from the top: a touch at its center, then 6 points left of its frame.
    r.record("centerReaches", found.map { control in
        let frame = control.convert(control.bounds, to: host.view)
        return reachesSwitch(host.view, CGPoint(x: frame.midX, y: frame.midY), control)
    })
    r.record("besideReaches", found.map { control in
        let frame = control.convert(control.bounds, to: host.view)
        return reachesSwitch(host.view, CGPoint(x: frame.minX - 6, y: frame.midY), control)
    })
}
