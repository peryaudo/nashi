// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_Key_text(_ r: Recorder) {
    let keys: [NSAttributedString.Key] = [
        .link,
        .replacementIndex,
        .shadow,
        .suggestionHighlight,
        .textEffect,
        .textHighlightColorScheme,
        .textHighlightStyle,
        .textItemTag,
    ]
    _ = keys
    r.record("compiled", true)
}
