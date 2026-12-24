// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireAll<T: Hashable & Sendable>(_ value: T) {}

@MainActor
func probe_SwiftUI_ViewEffects_compile_color_white(_ r: Recorder) {
    let spaces: [Color.RGBColorSpace] = [.sRGB, .sRGBLinear, .displayP3]
    for space in spaces { requireAll(space) }
    let colors = [Color(white: 0.5), Color(.sRGBLinear, white: 0.5), Color(white: 0.5, opacity: 0.5),
                  Color(.displayP3, white: 0.5, opacity: 0.5)]
    _ = colors
    r.record("compiles", true)
}
