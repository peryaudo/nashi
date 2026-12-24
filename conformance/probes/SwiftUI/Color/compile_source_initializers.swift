// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_source_initializers(_ r: Recorder) {
    let _: (Color.Resolved) -> Color = { Color($0) }
    let _: (UIColor) -> Color = { Color(uiColor: $0) }
    let _: (CGColor) -> Color = { Color(cgColor: $0) }
    let _: (String, Bundle?) -> Color = { Color($0, bundle: $1) }
    let _: () -> Color = { Color("name") }
    let _: (Color) -> CGColor? = { $0.cgColor }
    r.record("compiles", true)
}
