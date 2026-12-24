// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_named_colors(_ r: Recorder) {
    let _: () -> [Color] = {
        [Color.black, Color.blue, Color.brown, Color.cyan, Color.gray, Color.green, Color.indigo, Color.mint,
         Color.orange, Color.pink, Color.purple, Color.teal, Color.white, Color.yellow,
         Color.accentColor, Color.primary, Color.secondary]
    }
    r.record("compiles", true)
}
