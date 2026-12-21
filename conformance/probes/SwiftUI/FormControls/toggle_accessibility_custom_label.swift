// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

private func rectValues(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
func probe_SwiftUI_FormControls_toggle_accessibility_custom_label(_ r: Recorder) {
    let root = Toggle(isOn: .constant(true)) {
        Color.red.frame(width: 20, height: 14)
    }
    .frame(width: 240)
    .disabled(false)
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    r.record("windowFrame", rectValues(window.frame), as: .geometry)
    let controls = descendants(host.view).compactMap { $0 as? UISwitch }
    r.record("switchCount", controls.count)
    for (index, control) in controls.enumerated() {
        control.accessibilityLabel = "Custom switch"
        let key = "switch" + String(index)
        r.record(key + ".isOn", control.isOn)
        r.record(key + ".isEnabled", control.isEnabled)
        r.record(key + ".rootFrame", rectValues(control.convert(control.bounds, to: window)), as: .geometry)
        r.record(key + ".isElement", control.isAccessibilityElement)
        r.record(key + ".label", control.accessibilityLabel)
        r.record(key + ".value", control.accessibilityValue)
        let traits: UIAccessibilityTraits = control.accessibilityTraits
        r.record(key + ".traits", UInt64(traits.rawValue))
        r.record(key + ".accessibilityFrame", rectValues(control.accessibilityFrame), as: .geometry)
    }
    r.snapshotCurrent("hierarchy", window)
}
