// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Image_init_systemName_variableValue(_ r: Recorder) {
    let reference = {
        let _: (String, Double?) -> Image = Image.init(systemName:variableValue:)
    }
    _ = reference
    r.record("compiles", true)
}
