// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_type_Image_Scale(_ r: Recorder) {
    let reference = {
        let _: Image.Scale.Type = Image.Scale.self
    }
    _ = reference
    r.record("compiles", true)
}
