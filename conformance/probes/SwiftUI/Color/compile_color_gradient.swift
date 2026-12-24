// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_color_gradient(_ r: Recorder) {
    let _: (Color) -> AnyGradient = { $0.gradient }
    r.record("compiles", true)
}
