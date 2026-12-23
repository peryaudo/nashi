// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_raw_values_accessibility_keys(_ r: Recorder) {
    r.record("accessibilitySpeechAnnouncementPriority", NSAttributedString.Key.accessibilitySpeechAnnouncementPriority.rawValue)
    r.record("accessibilitySpeechIPANotation", NSAttributedString.Key.accessibilitySpeechIPANotation.rawValue)
    r.record("accessibilitySpeechLanguage", NSAttributedString.Key.accessibilitySpeechLanguage.rawValue)
    r.record("accessibilitySpeechPitch", NSAttributedString.Key.accessibilitySpeechPitch.rawValue)
    r.record("accessibilitySpeechPunctuation", NSAttributedString.Key.accessibilitySpeechPunctuation.rawValue)
    r.record("accessibilitySpeechQueueAnnouncement", NSAttributedString.Key.accessibilitySpeechQueueAnnouncement.rawValue)
    r.record("accessibilitySpeechSpellOut", NSAttributedString.Key.accessibilitySpeechSpellOut.rawValue)
    r.record("accessibilityTextCustom", NSAttributedString.Key.accessibilityTextCustom.rawValue)
    r.record("accessibilityTextHeadingLevel", NSAttributedString.Key.accessibilityTextHeadingLevel.rawValue)
    r.record("UIAccessibilityTextAttributeContext", NSAttributedString.Key.UIAccessibilityTextAttributeContext.rawValue)
}
