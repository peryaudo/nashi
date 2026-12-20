// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_panda_among_bamboo(_ r: Recorder) {
    let initial = FillStyle()
    var style = initial
    style.isAntialiased = false
    r.record("changed", [style.isEOFilled, style.isAntialiased])
    r.record("equal", initial == style)
    style.isEOFilled = true
    r.record("both", [style.isEOFilled, style.isAntialiased])
}
