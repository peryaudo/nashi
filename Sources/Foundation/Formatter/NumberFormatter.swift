// SPDX-License-Identifier: Apache-2.0
// The class NumberFormatter and its enumerations Style, Behavior, PadPosition and RoundingMode,
// from https://developer.apple.com/documentation/foundation/numberformatter and the pages of its
// members and cases (docs/spec/Foundation/NumberFormatter.md). The raw values of the cases are
// the oracle's (style_raw_values, behavior_raw_values, padPosition_raw_values,
// roundingMode_raw_values). The initializers, NSCoding and NSCopying are Formatter's.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSNumberFormatter)
open class NumberFormatter: Formatter, @unchecked Sendable {
    @frozen
    public enum Style: UInt, Sendable, BitwiseCopyable {
        case none = 0
        case decimal = 1
        case currency = 2
        case percent = 3
        case scientific = 4
        case spellOut = 5
        case ordinal = 6
        case currencyISOCode = 8
        case currencyPlural = 9
        case currencyAccounting = 10
    }

    @frozen
    public enum Behavior: UInt, Sendable, BitwiseCopyable {
        case `default` = 0
        case behavior10_4 = 1040
    }

    @frozen
    public enum PadPosition: UInt, Sendable, BitwiseCopyable {
        case beforePrefix = 0
        case afterPrefix = 1
        case beforeSuffix = 2
        case afterSuffix = 3
    }

    @frozen
    public enum RoundingMode: UInt, Sendable, BitwiseCopyable {
        case ceiling = 0
        case floor = 1
        case down = 2
        case up = 3
        case halfEven = 4
        case halfDown = 5
        case halfUp = 6
    }

    open class func setDefaultFormatterBehavior(_ behavior: NumberFormatter.Behavior) {
        nashiUnimplemented("NumberFormatter.setDefaultFormatterBehavior(_:)")
    }

    open class func defaultFormatterBehavior() -> NumberFormatter.Behavior {
        nashiUnimplemented("NumberFormatter.defaultFormatterBehavior()")
    }

    open class func localizedString(from num: NSNumber, number nstyle: NumberFormatter.Style) -> String {
        nashiUnimplemented("NumberFormatter.localizedString(from:number:)")
    }

    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, range rangep: UnsafeMutablePointer<NSRange>?) throws {
        nashiUnimplemented("NumberFormatter.getObjectValue(_:for:range:)")
    }

    open func number(from string: String) -> NSNumber? {
        nashiUnimplemented("NumberFormatter.number(from:)")
    }

    open func string(from number: NSNumber) -> String? {
        nashiUnimplemented("NumberFormatter.string(from:)")
    }

    open var formatterBehavior: NumberFormatter.Behavior {
        get { nashiUnimplemented("NumberFormatter.formatterBehavior") }
        set { nashiUnimplemented("NumberFormatter.formatterBehavior") }
    }

    open var numberStyle: NumberFormatter.Style {
        get { nashiUnimplemented("NumberFormatter.numberStyle") }
        set { nashiUnimplemented("NumberFormatter.numberStyle") }
    }

    open var generatesDecimalNumbers: Bool {
        get { nashiUnimplemented("NumberFormatter.generatesDecimalNumbers") }
        set { nashiUnimplemented("NumberFormatter.generatesDecimalNumbers") }
    }

    open var locale: Locale! {
        get { nashiUnimplemented("NumberFormatter.locale") }
        set { nashiUnimplemented("NumberFormatter.locale") }
    }

    open var roundingIncrement: NSNumber! {
        get { nashiUnimplemented("NumberFormatter.roundingIncrement") }
        set { nashiUnimplemented("NumberFormatter.roundingIncrement") }
    }

    open var roundingMode: NumberFormatter.RoundingMode {
        get { nashiUnimplemented("NumberFormatter.roundingMode") }
        set { nashiUnimplemented("NumberFormatter.roundingMode") }
    }

    open var minimumIntegerDigits: Int {
        get { nashiUnimplemented("NumberFormatter.minimumIntegerDigits") }
        set { nashiUnimplemented("NumberFormatter.minimumIntegerDigits") }
    }

    open var maximumIntegerDigits: Int {
        get { nashiUnimplemented("NumberFormatter.maximumIntegerDigits") }
        set { nashiUnimplemented("NumberFormatter.maximumIntegerDigits") }
    }

    open var minimumFractionDigits: Int {
        get { nashiUnimplemented("NumberFormatter.minimumFractionDigits") }
        set { nashiUnimplemented("NumberFormatter.minimumFractionDigits") }
    }

    open var maximumFractionDigits: Int {
        get { nashiUnimplemented("NumberFormatter.maximumFractionDigits") }
        set { nashiUnimplemented("NumberFormatter.maximumFractionDigits") }
    }

    open var usesSignificantDigits: Bool {
        get { nashiUnimplemented("NumberFormatter.usesSignificantDigits") }
        set { nashiUnimplemented("NumberFormatter.usesSignificantDigits") }
    }

    open var minimumSignificantDigits: Int {
        get { nashiUnimplemented("NumberFormatter.minimumSignificantDigits") }
        set { nashiUnimplemented("NumberFormatter.minimumSignificantDigits") }
    }

    open var maximumSignificantDigits: Int {
        get { nashiUnimplemented("NumberFormatter.maximumSignificantDigits") }
        set { nashiUnimplemented("NumberFormatter.maximumSignificantDigits") }
    }

    open var formattingContext: Formatter.Context {
        get { nashiUnimplemented("NumberFormatter.formattingContext") }
        set { nashiUnimplemented("NumberFormatter.formattingContext") }
    }

    open var formatWidth: Int {
        get { nashiUnimplemented("NumberFormatter.formatWidth") }
        set { nashiUnimplemented("NumberFormatter.formatWidth") }
    }

    open var negativeFormat: String! {
        get { nashiUnimplemented("NumberFormatter.negativeFormat") }
        set { nashiUnimplemented("NumberFormatter.negativeFormat") }
    }

    open var positiveFormat: String! {
        get { nashiUnimplemented("NumberFormatter.positiveFormat") }
        set { nashiUnimplemented("NumberFormatter.positiveFormat") }
    }

    open var multiplier: NSNumber? {
        get { nashiUnimplemented("NumberFormatter.multiplier") }
        set { nashiUnimplemented("NumberFormatter.multiplier") }
    }

    open var percentSymbol: String! {
        get { nashiUnimplemented("NumberFormatter.percentSymbol") }
        set { nashiUnimplemented("NumberFormatter.percentSymbol") }
    }

    open var perMillSymbol: String! {
        get { nashiUnimplemented("NumberFormatter.perMillSymbol") }
        set { nashiUnimplemented("NumberFormatter.perMillSymbol") }
    }

    open var minusSign: String! {
        get { nashiUnimplemented("NumberFormatter.minusSign") }
        set { nashiUnimplemented("NumberFormatter.minusSign") }
    }

    open var plusSign: String! {
        get { nashiUnimplemented("NumberFormatter.plusSign") }
        set { nashiUnimplemented("NumberFormatter.plusSign") }
    }

    open var exponentSymbol: String! {
        get { nashiUnimplemented("NumberFormatter.exponentSymbol") }
        set { nashiUnimplemented("NumberFormatter.exponentSymbol") }
    }

    open var zeroSymbol: String? {
        get { nashiUnimplemented("NumberFormatter.zeroSymbol") }
        set { nashiUnimplemented("NumberFormatter.zeroSymbol") }
    }

    open var nilSymbol: String {
        get { nashiUnimplemented("NumberFormatter.nilSymbol") }
        set { nashiUnimplemented("NumberFormatter.nilSymbol") }
    }

    open var notANumberSymbol: String! {
        get { nashiUnimplemented("NumberFormatter.notANumberSymbol") }
        set { nashiUnimplemented("NumberFormatter.notANumberSymbol") }
    }

    open var negativeInfinitySymbol: String {
        get { nashiUnimplemented("NumberFormatter.negativeInfinitySymbol") }
        set { nashiUnimplemented("NumberFormatter.negativeInfinitySymbol") }
    }

    open var positiveInfinitySymbol: String {
        get { nashiUnimplemented("NumberFormatter.positiveInfinitySymbol") }
        set { nashiUnimplemented("NumberFormatter.positiveInfinitySymbol") }
    }

    open var currencySymbol: String! {
        get { nashiUnimplemented("NumberFormatter.currencySymbol") }
        set { nashiUnimplemented("NumberFormatter.currencySymbol") }
    }

    open var currencyCode: String! {
        get { nashiUnimplemented("NumberFormatter.currencyCode") }
        set { nashiUnimplemented("NumberFormatter.currencyCode") }
    }

    open var internationalCurrencySymbol: String! {
        get { nashiUnimplemented("NumberFormatter.internationalCurrencySymbol") }
        set { nashiUnimplemented("NumberFormatter.internationalCurrencySymbol") }
    }

    open var currencyGroupingSeparator: String! {
        get { nashiUnimplemented("NumberFormatter.currencyGroupingSeparator") }
        set { nashiUnimplemented("NumberFormatter.currencyGroupingSeparator") }
    }

    open var positivePrefix: String! {
        get { nashiUnimplemented("NumberFormatter.positivePrefix") }
        set { nashiUnimplemented("NumberFormatter.positivePrefix") }
    }

    open var positiveSuffix: String! {
        get { nashiUnimplemented("NumberFormatter.positiveSuffix") }
        set { nashiUnimplemented("NumberFormatter.positiveSuffix") }
    }

    open var negativePrefix: String! {
        get { nashiUnimplemented("NumberFormatter.negativePrefix") }
        set { nashiUnimplemented("NumberFormatter.negativePrefix") }
    }

    open var negativeSuffix: String! {
        get { nashiUnimplemented("NumberFormatter.negativeSuffix") }
        set { nashiUnimplemented("NumberFormatter.negativeSuffix") }
    }

    open var textAttributesForNegativeValues: [String : Any]? {
        get { nashiUnimplemented("NumberFormatter.textAttributesForNegativeValues") }
        set { nashiUnimplemented("NumberFormatter.textAttributesForNegativeValues") }
    }

    open var textAttributesForPositiveValues: [String : Any]? {
        get { nashiUnimplemented("NumberFormatter.textAttributesForPositiveValues") }
        set { nashiUnimplemented("NumberFormatter.textAttributesForPositiveValues") }
    }

    open var textAttributesForZero: [String : Any]? {
        get { nashiUnimplemented("NumberFormatter.textAttributesForZero") }
        set { nashiUnimplemented("NumberFormatter.textAttributesForZero") }
    }

    open var textAttributesForNil: [String : Any]? {
        get { nashiUnimplemented("NumberFormatter.textAttributesForNil") }
        set { nashiUnimplemented("NumberFormatter.textAttributesForNil") }
    }

    open var textAttributesForNotANumber: [String : Any]? {
        get { nashiUnimplemented("NumberFormatter.textAttributesForNotANumber") }
        set { nashiUnimplemented("NumberFormatter.textAttributesForNotANumber") }
    }

    open var textAttributesForPositiveInfinity: [String : Any]? {
        get { nashiUnimplemented("NumberFormatter.textAttributesForPositiveInfinity") }
        set { nashiUnimplemented("NumberFormatter.textAttributesForPositiveInfinity") }
    }

    open var textAttributesForNegativeInfinity: [String : Any]? {
        get { nashiUnimplemented("NumberFormatter.textAttributesForNegativeInfinity") }
        set { nashiUnimplemented("NumberFormatter.textAttributesForNegativeInfinity") }
    }

    open var groupingSeparator: String! {
        get { nashiUnimplemented("NumberFormatter.groupingSeparator") }
        set { nashiUnimplemented("NumberFormatter.groupingSeparator") }
    }

    open var usesGroupingSeparator: Bool {
        get { nashiUnimplemented("NumberFormatter.usesGroupingSeparator") }
        set { nashiUnimplemented("NumberFormatter.usesGroupingSeparator") }
    }

    open var decimalSeparator: String! {
        get { nashiUnimplemented("NumberFormatter.decimalSeparator") }
        set { nashiUnimplemented("NumberFormatter.decimalSeparator") }
    }

    open var alwaysShowsDecimalSeparator: Bool {
        get { nashiUnimplemented("NumberFormatter.alwaysShowsDecimalSeparator") }
        set { nashiUnimplemented("NumberFormatter.alwaysShowsDecimalSeparator") }
    }

    open var currencyDecimalSeparator: String! {
        get { nashiUnimplemented("NumberFormatter.currencyDecimalSeparator") }
        set { nashiUnimplemented("NumberFormatter.currencyDecimalSeparator") }
    }

    open var groupingSize: Int {
        get { nashiUnimplemented("NumberFormatter.groupingSize") }
        set { nashiUnimplemented("NumberFormatter.groupingSize") }
    }

    open var secondaryGroupingSize: Int {
        get { nashiUnimplemented("NumberFormatter.secondaryGroupingSize") }
        set { nashiUnimplemented("NumberFormatter.secondaryGroupingSize") }
    }

    open var paddingCharacter: String! {
        get { nashiUnimplemented("NumberFormatter.paddingCharacter") }
        set { nashiUnimplemented("NumberFormatter.paddingCharacter") }
    }

    open var paddingPosition: NumberFormatter.PadPosition {
        get { nashiUnimplemented("NumberFormatter.paddingPosition") }
        set { nashiUnimplemented("NumberFormatter.paddingPosition") }
    }

    open var allowsFloats: Bool {
        get { nashiUnimplemented("NumberFormatter.allowsFloats") }
        set { nashiUnimplemented("NumberFormatter.allowsFloats") }
    }

    open var minimum: NSNumber? {
        get { nashiUnimplemented("NumberFormatter.minimum") }
        set { nashiUnimplemented("NumberFormatter.minimum") }
    }

    open var maximum: NSNumber? {
        get { nashiUnimplemented("NumberFormatter.maximum") }
        set { nashiUnimplemented("NumberFormatter.maximum") }
    }

    open var isLenient: Bool {
        get { nashiUnimplemented("NumberFormatter.isLenient") }
        set { nashiUnimplemented("NumberFormatter.isLenient") }
    }

    open var isPartialStringValidationEnabled: Bool {
        get { nashiUnimplemented("NumberFormatter.isPartialStringValidationEnabled") }
        set { nashiUnimplemented("NumberFormatter.isPartialStringValidationEnabled") }
    }

    @available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, *)
    open var minimumGroupingDigits: Int {
        get { nashiUnimplemented("NumberFormatter.minimumGroupingDigits") }
        set { nashiUnimplemented("NumberFormatter.minimumGroupingDigits") }
    }
}
