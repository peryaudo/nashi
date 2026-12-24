// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Image_init_systemName(_ r: Recorder) {
    let reference = {
        let _: (String) -> Image = Image.init(systemName:)
    }
    _ = reference
    r.record("compiles", true)
}
