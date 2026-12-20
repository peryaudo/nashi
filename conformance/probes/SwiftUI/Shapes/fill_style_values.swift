// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_fill_style_values(_ r: Recorder) {
    let initial = FillStyle()
    let custom = FillStyle(eoFill: true, antialiased: false)
    r.record("default", [initial.isEOFilled, initial.isAntialiased])
    r.record("custom", [custom.isEOFilled, custom.isAntialiased])
}
