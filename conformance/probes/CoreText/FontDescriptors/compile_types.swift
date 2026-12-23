// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_types(_ r: Recorder) {
    let _: CTFontSymbolicTraits.Type = CTFontSymbolicTraits.self
    let _: CTFontStylisticClass.Type = CTFontStylisticClass.self
    let _: CTFontTableOptions.Type = CTFontTableOptions.self
    let _: CFSet.Type = CFSet.self
    let _: CFCharacterSet.Type = CFCharacterSet.self
    r.record("compiled", true)
}
