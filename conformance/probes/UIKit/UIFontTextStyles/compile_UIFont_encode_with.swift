// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_encode_with(_ r: Recorder) {
    let _: (UIFont, NSCoder) -> Void = { $0.encode(with: $1) }
    r.record("compiled", true)
}
