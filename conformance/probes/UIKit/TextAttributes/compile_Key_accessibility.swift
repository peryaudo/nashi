// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_Key_accessibility(_ r: Recorder) {
    let keys: [NSAttributedString.Key] = [
        .accessibilitySpeechAnnouncementPriority,
        .accessibilitySpeechIPANotation,
        .accessibilitySpeechLanguage,
        .accessibilitySpeechPitch,
        .accessibilitySpeechPunctuation,
        .accessibilitySpeechQueueAnnouncement,
        .accessibilitySpeechSpellOut,
        .accessibilityTextCustom,
        .accessibilityTextHeadingLevel,
        .UIAccessibilityTextAttributeContext,
    ]
    _ = keys
    r.record("compiled", true)
}
