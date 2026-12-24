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

@MainActor
func probe_SwiftUI_Color_cgcolor_of_resolved(_ r: Recorder) {
    observeCG(r, "encoded", Color.Resolved(red: 0.2, green: 0.4, blue: 0.6, opacity: 0.8).cgColor)
    observeCG(r, "wide", Color.Resolved(colorSpace: .displayP3, red: 1, green: 0, blue: 0).cgColor)
    observeCG(r, "beyond", Color.Resolved(colorSpace: .sRGBLinear, red: -0.5, green: 1.5, blue: 0, opacity: 0).cgColor)
}
