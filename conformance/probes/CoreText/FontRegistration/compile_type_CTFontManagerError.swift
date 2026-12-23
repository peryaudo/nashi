// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_compile_type_CTFontManagerError(_ r: Recorder) {
    let _: CTFontManagerError.Type = CTFontManagerError.self
    r.record("compiled", true)
}
