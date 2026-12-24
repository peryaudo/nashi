// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AssetImages_compile_conformances_Image_Interpolation(_ r: Recorder) {
    let compile = {
        func require0<T: Equatable>(_ type: T.Type) {}
        require0(Image.Interpolation.self)
        func require1<T: Hashable>(_ type: T.Type) {}
        require1(Image.Interpolation.self)
        func require2<T: Sendable>(_ type: T.Type) {}
        require2(Image.Interpolation.self)
        func require3<T: SendableMetatype>(_ type: T.Type) {}
        require3(Image.Interpolation.self)
    }
    _ = compile
    r.record("compiles", true)
}
