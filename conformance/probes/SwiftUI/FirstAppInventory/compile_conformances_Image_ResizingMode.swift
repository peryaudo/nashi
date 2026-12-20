// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Image_ResizingMode(_ r: Recorder) {
    let compile = {
        func require0<T: Equatable>(_ type: T.Type) {}
        require0(Image.ResizingMode.self)
        func require1<T: Hashable>(_ type: T.Type) {}
        require1(Image.ResizingMode.self)
        func require2<T: Sendable>(_ type: T.Type) {}
        require2(Image.ResizingMode.self)
        func require3<T: SendableMetatype>(_ type: T.Type) {}
        require3(Image.ResizingMode.self)
    }
    _ = compile
    r.record("compiles", true)
}
