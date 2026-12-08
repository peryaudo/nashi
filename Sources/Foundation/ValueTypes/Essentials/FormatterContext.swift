// SPDX-License-Identifier: Apache-2.0
// The enumeration Formatter.Context is the C type of _FoundationCShims' NashiFormatterTypes.h;
// here it gets its Swift name and what ICU is given for each case. Adapted from Apple's
// swiftlang/swift-corelibs-foundation (Sources/Foundation/Formatter.swift at the pin of
// ICUDateFormatter.swift): the six cases of the enumeration it declares; their raw values are
// those the oracle recorded (`Context_raw_values`).

internal import _FoundationICU
import _NashiFormatterTypes

extension Formatter {
    public typealias Context = __NSFormattingContext
}

extension Formatter.Context {
    /// The capitalization ICU is given for the context, nil for none. A raw value that is no
    /// case's gives none, as `unknown` does.
    var icuContext: UDisplayContext? {
        switch self {
        case .standalone: UDISPCTX_CAPITALIZATION_FOR_STANDALONE
        case .listItem: UDISPCTX_CAPITALIZATION_FOR_UI_LIST_OR_MENU
        case .beginningOfSentence: UDISPCTX_CAPITALIZATION_FOR_BEGINNING_OF_SENTENCE
        case .middleOfSentence: UDISPCTX_CAPITALIZATION_FOR_MIDDLE_OF_SENTENCE
        default: nil
        }
    }
}
