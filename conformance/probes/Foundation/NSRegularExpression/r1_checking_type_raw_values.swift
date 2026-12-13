// SPDX-License-Identifier: Apache-2.0
// R1: the raw values of the sixteen constants.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r1_checking_type_raw_values(_ r: Recorder) {
    r.record("orthography", NSTextCheckingResult.CheckingType.orthography.rawValue)
    r.record("spelling", NSTextCheckingResult.CheckingType.spelling.rawValue)
    r.record("grammar", NSTextCheckingResult.CheckingType.grammar.rawValue)
    r.record("date", NSTextCheckingResult.CheckingType.date.rawValue)
    r.record("address", NSTextCheckingResult.CheckingType.address.rawValue)
    r.record("link", NSTextCheckingResult.CheckingType.link.rawValue)
    r.record("quote", NSTextCheckingResult.CheckingType.quote.rawValue)
    r.record("dash", NSTextCheckingResult.CheckingType.dash.rawValue)
    r.record("replacement", NSTextCheckingResult.CheckingType.replacement.rawValue)
    r.record("correction", NSTextCheckingResult.CheckingType.correction.rawValue)
    r.record("regularExpression", NSTextCheckingResult.CheckingType.regularExpression.rawValue)
    r.record("phoneNumber", NSTextCheckingResult.CheckingType.phoneNumber.rawValue)
    r.record("transitInformation", NSTextCheckingResult.CheckingType.transitInformation.rawValue)
    r.record("allCustomTypes", NSTextCheckingResult.CheckingType.allCustomTypes.rawValue)
    r.record("allSystemTypes", NSTextCheckingResult.CheckingType.allSystemTypes.rawValue)
    r.record("allTypes", NSTextCheckingResult.CheckingType.allTypes.rawValue)
}
