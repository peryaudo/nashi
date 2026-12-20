// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SystemFont_picker_ideal_five_long(_ r: Recorder) {
    let picker = Picker("Choice", selection: .constant(10)) {
        Text(verbatim: "Longer").tag(10)
        Text(verbatim: "Longer").tag(20)
        Text(verbatim: "Longer").tag(30)
        Text(verbatim: "Longer").tag(40)
        Text(verbatim: "Longer").tag(50)
    }
    .pickerStyle(SegmentedPickerStyle())
    .environment(\.locale, Locale(identifier: "en_US"))
    let host = UIHostingController(rootView: picker)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)

    let size = host.sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
    let width = Double(size.width)
    let height = Double(size.height)
    r.record("ideal", text: TextMeasurement(
        lines: [.init(location: 0, length: 30, width: width, height: height)],
        width: width, height: height))
}
