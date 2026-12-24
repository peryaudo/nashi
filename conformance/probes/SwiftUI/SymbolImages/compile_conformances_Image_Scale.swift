// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_conformances_Image_Scale(_ r: Recorder) {
    let reference = {
        func require0<T: Equatable>(_ type: T.Type) {}
        require0(Image.Scale.self)
        func require1<T: Hashable>(_ type: T.Type) {}
        require1(Image.Scale.self)
        func require2<T: Sendable>(_ type: T.Type) {}
        require2(Image.Scale.self)
        func require3<T: SendableMetatype>(_ type: T.Type) {}
        require3(Image.Scale.self)
    }
    _ = reference
    r.record("compiles", true)
}
