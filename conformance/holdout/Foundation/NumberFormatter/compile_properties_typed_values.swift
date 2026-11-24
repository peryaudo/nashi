// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_properties_typed_values(_ r: Recorder) {
    let f = NumberFormatter()
    let style: NumberFormatter.Style = f.numberStyle
    let mode: NumberFormatter.RoundingMode = f.roundingMode
    let position: NumberFormatter.PadPosition = f.paddingPosition
    let context: Formatter.Context = f.formattingContext
    let locale: Locale? = f.locale
    let increment: NSNumber? = f.roundingIncrement
    let attributes: [String: Any]? = f.textAttributesForZero
    let zero: String? = f.zeroSymbol
    let none: String = f.nilSymbol
    _ = (style, mode, position, context, locale, increment, attributes, zero, none)
    r.record("compiled", true)
}
