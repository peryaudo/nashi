// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_Key_attachment(_ r: Recorder) {
    let keys: [NSAttributedString.Key] = [
        .adaptiveImageGlyph,
        .attachment,
    ]
    _ = keys
    r.record("compiled", true)
}
