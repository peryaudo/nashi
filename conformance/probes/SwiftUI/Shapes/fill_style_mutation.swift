// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_fill_style_mutation(_ r: Recorder) {
    let initial = FillStyle()
    var style = initial
    style.isEOFilled = true
    r.record("evenOdd", [style.isEOFilled, style.isAntialiased])
    style.isAntialiased = false
    r.record("antialias", [style.isEOFilled, style.isAntialiased])
    r.record("original", [initial.isEOFilled, initial.isAntialiased])
}
