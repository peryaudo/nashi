// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_conformances(_ r: Recorder) {
    func needOptions<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable
        & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) {}
    func needHashable<T: Equatable & Hashable>(_: T.Type) {}
    needOptions(CTFontSymbolicTraits.self)
    needOptions(CTFontStylisticClass.self)
    needOptions(CTFontTableOptions.self)
    needHashable(CTFontDescriptor.self)
    needHashable(CFSet.self)
    needHashable(CFCharacterSet.self)
    r.record("compiled", true)
}
