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
func probe_SwiftUI_Color_cgcolor_of_fixed_names(_ r: Recorder) {
    observeCG(r, "black", Color.black.cgColor)
    observeCG(r, "white", Color.white.cgColor)
    observeCG(r, "clear", Color.clear.cgColor)
}
