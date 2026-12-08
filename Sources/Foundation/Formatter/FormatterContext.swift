// SPDX-License-Identifier: Apache-2.0
// The enumeration Formatter.Context, from
// https://developer.apple.com/documentation/foundation/formatter/context and the pages of its
// six cases and of init(rawValue:) (docs/spec/Foundation/DateFormatter.md, "Declarations").
// The pages give no raw value of a case. The oracle records 0 for `unknown`
// (`formattingContext_default`); the others count up from it in the order of the page, as in
// Apple's swiftlang/swift-corelibs-foundation (Sources/Foundation/Formatter.swift at the pin of
// ICUDateFormatter.swift), which declares the enumeration with raw type Int and these cases in
// this order.

internal import _FoundationICU
import ObjectiveC
import FoundationEssentials

extension Formatter {
    public enum Context: Int, Sendable {
        case unknown
        case dynamic
        case standalone
        case listItem
        case beginningOfSentence
        case middleOfSentence
    }
}

extension Formatter.Context {
    /// The capitalization ICU is given for the context, nil for none.
    var icuContext: UDisplayContext? {
        switch self {
        case .unknown, .dynamic: nil
        case .standalone: UDISPCTX_CAPITALIZATION_FOR_STANDALONE
        case .listItem: UDISPCTX_CAPITALIZATION_FOR_UI_LIST_OR_MENU
        case .beginningOfSentence: UDISPCTX_CAPITALIZATION_FOR_BEGINNING_OF_SENTENCE
        case .middleOfSentence: UDISPCTX_CAPITALIZATION_FOR_MIDDLE_OF_SENTENCE
        }
    }
}
