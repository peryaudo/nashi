// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_Key_writingTools(_ r: Recorder) {
    let keys: [NSAttributedString.Key] = [
        .writingToolsExclusionAttributeName,
    ]
    _ = keys
    r.record("compiled", true)
}
