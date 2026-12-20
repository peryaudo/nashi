// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_postscriptName(_ r: Recorder) {
    let _: (UIFontDescriptor) -> String = { $0.postscriptName }
    r.record("compiled", true)
}
