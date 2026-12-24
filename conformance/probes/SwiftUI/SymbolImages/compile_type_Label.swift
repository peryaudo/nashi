// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_type_Label(_ r: Recorder) {
    let reference = {
        let _: Label<Text, Image>.Type = Label<Text, Image>.self
    }
    _ = reference
    r.record("compiles", true)
}
