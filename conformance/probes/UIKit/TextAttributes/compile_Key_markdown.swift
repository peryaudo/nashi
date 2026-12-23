// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_Key_markdown(_ r: Recorder) {
    let keys: [NSAttributedString.Key] = [
        .inlinePresentationIntent,
        .presentationIntentAttributeName,
        .markdownSourcePosition,
        .alternateDescription,
        .imageURL,
    ]
    _ = keys
    r.record("compiled", true)
}
