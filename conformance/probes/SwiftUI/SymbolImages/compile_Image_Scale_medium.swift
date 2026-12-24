// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Image_Scale_medium(_ r: Recorder) {
    let reference = {
        let _: Image.Scale = Image.Scale.medium
    }
    _ = reference
    r.record("compiles", true)
}
