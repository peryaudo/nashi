// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Width_expanded(_ r: Recorder) {
    let _: () -> UIFont.Width = { UIFont.Width.expanded }
    r.record("compiled", true)
}
