// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

private func observeCG(_ r: Recorder, _ key: String, _ color: CGColor?) {
    r.record(key + ".present", color != nil)
    guard let color else { return }
    r.record(key + ".space", color.colorSpace?.name.map { $0 as String })
    r.record(key + ".components", color.components?.map { Double($0) })
}

private func adaptive(_ light: (CGFloat, CGFloat, CGFloat), _ dark: (CGFloat, CGFloat, CGFloat)) -> UIColor {
    UIColor { traits in
        let value = traits.userInterfaceStyle == .dark ? dark : light
        return UIColor(red: value.0, green: value.1, blue: value.2, alpha: 1)
    }
}

@MainActor
func probe_SwiftUI_Color_cgcolor_of_adaptive_and_faded(_ r: Recorder) {
    observeCG(r, "provider", Color(uiColor: adaptive((0.1, 0.5, 0.9), (0.9, 0.6, 0.1))).cgColor)
    observeCG(r, "faded", Color(red: 0.2, green: 0.4, blue: 0.6).opacity(0.5).cgColor)
    observeCG(r, "system", Color.blue.cgColor)
}
