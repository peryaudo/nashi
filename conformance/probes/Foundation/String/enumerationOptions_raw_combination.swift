// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerationOptions_raw_combination(_ r: Recorder) {
    let o: NSString.EnumerationOptions = [.byWords, .reverse]
    r.record("combined", o.rawValue)
    r.record("localizedSentences", NSString.EnumerationOptions([.localized, .bySentences]).rawValue)
}
