// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_rgb_color_space(_ r: Recorder) {
    func need<T: Equatable & Hashable & Sendable & SendableMetatype>(_: T.Type) {}
    need(Color.RGBColorSpace.self)
    let _: [Color.RGBColorSpace] = [Color.RGBColorSpace.sRGB, Color.RGBColorSpace.sRGBLinear, Color.RGBColorSpace.displayP3]
    r.record("compiles", true)
}
