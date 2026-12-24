// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_EnvironmentValues_imageScale(_ r: Recorder) {
    let reference = {
        let _: KeyPath<EnvironmentValues, Image.Scale> = \EnvironmentValues.imageScale
        let _: WritableKeyPath<EnvironmentValues, Image.Scale> = \EnvironmentValues.imageScale
    }
    _ = reference
    r.record("compiles", true)
}
