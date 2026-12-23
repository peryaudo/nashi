// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_raw_values_markdown_translation_keys(_ r: Recorder) {
    r.record("inlinePresentationIntent", NSAttributedString.Key.inlinePresentationIntent.rawValue)
    r.record("presentationIntentAttributeName", NSAttributedString.Key.presentationIntentAttributeName.rawValue)
    r.record("markdownSourcePosition", NSAttributedString.Key.markdownSourcePosition.rawValue)
    r.record("alternateDescription", NSAttributedString.Key.alternateDescription.rawValue)
    r.record("imageURL", NSAttributedString.Key.imageURL.rawValue)
    r.record("languageIdentifier", NSAttributedString.Key.languageIdentifier.rawValue)
    r.record("morphology", NSAttributedString.Key.morphology.rawValue)
    r.record("inflectionRule", NSAttributedString.Key.inflectionRule.rawValue)
    r.record("inflectionAlternative", NSAttributedString.Key.inflectionAlternative.rawValue)
    r.record("agreeWithArgument", NSAttributedString.Key.agreeWithArgument.rawValue)
    r.record("agreeWithConcept", NSAttributedString.Key.agreeWithConcept.rawValue)
    r.record("referentConcept", NSAttributedString.Key.referentConcept.rawValue)
    r.record("localizedNumberFormat", NSAttributedString.Key.localizedNumberFormat.rawValue)
    r.record("listItemDelimiter", NSAttributedString.Key.listItemDelimiter.rawValue)
    r.record("writingToolsExclusionAttributeName", NSAttributedString.Key.writingToolsExclusionAttributeName.rawValue)
}
