// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_Key_translation(_ r: Recorder) {
    let keys: [NSAttributedString.Key] = [
        .languageIdentifier,
        .morphology,
        .inflectionRule,
        .inflectionAlternative,
        .agreeWithArgument,
        .agreeWithConcept,
        .referentConcept,
        .localizedNumberFormat,
    ]
    _ = keys
    r.record("compiled", true)
}
