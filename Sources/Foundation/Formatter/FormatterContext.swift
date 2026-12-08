// SPDX-License-Identifier: Apache-2.0
// The enumeration Formatter.Context is that of include/Foundation/NSFormatter.h; here it gets its
// Swift name and what ICU is given for each case.

internal import _FoundationICU
import ObjectiveC
import FoundationEssentials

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
