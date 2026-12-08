// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerationOptions_raw_values(_ r: Recorder) {
    typealias O = NSString.EnumerationOptions
    r.record("byLines", O.byLines.rawValue)
    r.record("byParagraphs", O.byParagraphs.rawValue)
    r.record("byComposedCharacterSequences", O.byComposedCharacterSequences.rawValue)
    r.record("byWords", O.byWords.rawValue)
    r.record("bySentences", O.bySentences.rawValue)
    r.record("reverse", O.reverse.rawValue)
    r.record("substringNotRequired", O.substringNotRequired.rawValue)
    r.record("localized", O.localized.rawValue)
}
