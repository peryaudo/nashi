// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_View_imageScale(_ r: Recorder) {
    let reference = {
        _ = Color.red.imageScale(Image.Scale.large)
    }
    _ = reference
    r.record("compiles", true)
}
