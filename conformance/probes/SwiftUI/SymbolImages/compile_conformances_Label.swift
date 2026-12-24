// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_conformances_Label(_ r: Recorder) {
    let reference = {
        func require0<T: View>(_ type: T.Type) {}
        require0(Label<Text, Image>.self)
    }
    _ = reference
    r.record("compiles", true)
}
