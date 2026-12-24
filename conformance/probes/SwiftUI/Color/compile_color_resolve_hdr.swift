// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_color_resolve_hdr(_ r: Recorder) {
    let _: (Color, EnvironmentValues) -> Color.ResolvedHDR = { $0.resolveHDR(in: $1) }
    r.record("compiles", true)
}
