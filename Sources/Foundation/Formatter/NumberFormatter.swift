// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/numberformatter
// See docs/spec/Foundation/NumberFormatter.md for the oracle observations.

import ObjectiveC
import FoundationEssentials
internal import _FoundationICU
internal import Synchronization

@objc(NSNumberFormatter)
open class NumberFormatter: Formatter, @unchecked Sendable {
    public typealias Style = __NSNumberFormatterStyle
    public typealias Behavior = __NSNumberFormatterBehavior
    public typealias PadPosition = __NSNumberFormatterPadPosition
    public typealias RoundingMode = __NSNumberFormatterRoundingMode

    private static let defaultBehavior = Mutex(Behavior.behavior10_4)
    private let state = Mutex(NumberFormatState())

    public override init() {
        super.init()
        formatterBehavior = NumberFormatter.defaultFormatterBehavior()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        guard let decoded = NumberFormatState(coder: coder) else { return nil }
        state.withLock { $0 = decoded }
    }

    @objc(encodeWithCoder:)
    open override func encode(with coder: NSCoder) {
        let snapshot = state.withLock { $0 }
        snapshot.encode(with: coder)
    }

    open override func copy(with zone: NSZone? = nil) -> Any {
        let result = NumberFormatter()
        let snapshot = state.withLock { $0 }
        result.state.withLock { $0 = snapshot }
        return result
    }

    open class func setDefaultFormatterBehavior(_ behavior: Behavior) {
        defaultBehavior.withLock { $0 = behavior == .default ? .behavior10_4 : behavior }
    }

    open class func defaultFormatterBehavior() -> Behavior {
        defaultBehavior.withLock { $0 }
    }

    open class func localizedString(from num: NSNumber, number nstyle: Style) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = nstyle
        return formatter.string(from: num)!
    }

    private var format: NumberFormat {
        NumberFormat(state.withLock { $0.settings })
    }

    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String,
                             range rangep: UnsafeMutablePointer<NSRange>?) throws {
        let text = Array(string.utf16)
        let start = rangep?.pointee.location ?? 0
        let length = rangep?.pointee.length ?? text.count
        obj?.pointee = nil
        guard start >= 0, start <= text.count, length >= 0, length <= text.count - start else {
            fatalError("NumberFormatter.getObjectValue: range outside the string")
        }
        if text.isEmpty { return }
        guard let (number, used) = format.parse(Array(text[start..<(start + length)]), entire: false) else {
            throw CocoaError(.formatting)
        }
        rangep?.pointee.length = used
        obj?.pointee = number
    }

    open func number(from string: String) -> NSNumber? {
        format.parse(Array(string.utf16), entire: true)?.0
    }

    open override func string(for obj: Any?) -> String? {
        guard let obj else { return nilSymbol }
        if let number = obj as? NSNumber { return string(from: number) }
        if let decimal = obj as? Decimal { return string(from: NSDecimalNumber(string: decimal.description)) }
        return nil
    }

    open func string(from number: NSNumber) -> String? {
        format.string(number)
    }

    open var formatterBehavior: Behavior {
        get { state.withLock { Behavior(rawValue: $0.settings.behavior)! } }
        set {
            let behavior = newValue == .default ? NumberFormatter.defaultFormatterBehavior() : newValue
            state.withLock { $0.settings.behavior = behavior.rawValue }
        }
    }

    @objc open var numberStyle: Style {
        get { state.withLock { $0.settings.style } }
        set { state.withLock { $0.settings.styleValue = newValue.rawValue } }
    }

    open var locale: Locale! {
        get { state.withLock { $0.settings.locale } }
        set { state.withLock { $0.settings.locale = newValue ?? .current } }
    }

    open var formattingContext: Formatter.Context {
        get { state.withLock { $0.settings.context } }
        set { state.withLock { $0.settings.contextValue = newValue.rawValue } }
    }

    open var roundingMode: RoundingMode {
        get { state.withLock { RoundingMode(rawValue: $0.settings.rounding)! } }
        set { state.withLock { $0.settings.rounding = newValue.rawValue } }
    }

    open var paddingPosition: PadPosition {
        get { state.withLock { PadPosition(rawValue: $0.settings.padding)! } }
        set { state.withLock { $0.settings.padding = newValue.rawValue } }
    }

    open var roundingIncrement: NSNumber! {
        get { state.withLock { $0.settings.increment?.number ?? 0 } }
        set {
            let value = newValue.map(StoredNumber.init)
            state.withLock { $0.settings.increment = value }
        }
    }

    open var multiplier: NSNumber? {
        get { format.multiplier }
        set {
            let value = newValue.map(StoredNumber.init)
            state.withLock { $0.settings.multiplier = value }
        }
    }

    open var positiveFormat: String! {
        get { format.positivePattern }
        set { state.withLock { $0.settings.positive = newValue } }
    }

    open var negativeFormat: String! {
        get { format.negativePattern }
        set { state.withLock { $0.settings.negative = newValue } }
    }

    open var minimum: NSNumber? {
        get { state.withLock { $0.settings.minimum?.number } }
        set {
            let value = newValue.map(StoredNumber.init)
            state.withLock { $0.settings.minimum = value }
        }
    }

    open var maximum: NSNumber? {
        get { state.withLock { $0.settings.maximum?.number } }
        set {
            let value = newValue.map(StoredNumber.init)
            state.withLock { $0.settings.maximum = value }
        }
    }

    open var zeroSymbol: String? {
        get { state.withLock { $0.settings.zeroSymbol } }
        set { state.withLock { $0.settings.zeroSymbol = newValue } }
    }

    open var nilSymbol: String {
        get { state.withLock { $0.settings.nilSymbol } }
        set { state.withLock { $0.settings.nilSymbol = newValue } }
    }

    open var positiveInfinitySymbol: String {
        get { state.withLock { $0.settings.positiveInfinitySymbol } }
        set { state.withLock { $0.settings.positiveInfinitySymbol = newValue } }
    }

    open var negativeInfinitySymbol: String {
        get { state.withLock { $0.settings.negativeInfinitySymbol } }
        set { state.withLock { $0.settings.negativeInfinitySymbol = newValue } }
    }

    open var generatesDecimalNumbers: Bool {
        get { state.withLock { $0.settings.generatesDecimalNumbers } }
        set { state.withLock { $0.settings.generatesDecimalNumbers = newValue } }
    }

    open var allowsFloats: Bool {
        get { state.withLock { $0.settings.allowsFloats } }
        set { state.withLock { $0.settings.allowsFloats = newValue } }
    }

    open var isPartialStringValidationEnabled: Bool {
        get { state.withLock { $0.settings.isPartialStringValidationEnabled } }
        set { state.withLock { $0.settings.isPartialStringValidationEnabled = newValue } }
    }

    open var isLenient: Bool {
        get { state.withLock { $0.settings.isLenient } }
        set { state.withLock { $0.settings.isLenient = newValue } }
    }

    open var percentSymbol: String! {
        get { format.symbol(UNUM_PERCENT_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_PERCENT_SYMBOL.rawValue)] = newValue } }
    }

    open var perMillSymbol: String! {
        get { format.symbol(UNUM_PERMILL_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_PERMILL_SYMBOL.rawValue)] = newValue } }
    }

    open var minusSign: String! {
        get { format.symbol(UNUM_MINUS_SIGN_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_MINUS_SIGN_SYMBOL.rawValue)] = newValue } }
    }

    open var plusSign: String! {
        get { format.symbol(UNUM_PLUS_SIGN_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_PLUS_SIGN_SYMBOL.rawValue)] = newValue } }
    }

    open var exponentSymbol: String! {
        get { format.symbol(UNUM_EXPONENTIAL_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_EXPONENTIAL_SYMBOL.rawValue)] = newValue } }
    }

    open var notANumberSymbol: String! {
        get { format.symbol(UNUM_NAN_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_NAN_SYMBOL.rawValue)] = newValue } }
    }

    open var currencySymbol: String! {
        get { format.symbol(UNUM_CURRENCY_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_CURRENCY_SYMBOL.rawValue)] = newValue } }
    }

    open var internationalCurrencySymbol: String! {
        get { format.symbol(UNUM_INTL_CURRENCY_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_INTL_CURRENCY_SYMBOL.rawValue)] = newValue } }
    }

    open var currencyGroupingSeparator: String! {
        get { format.symbol(UNUM_MONETARY_GROUPING_SEPARATOR_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_MONETARY_GROUPING_SEPARATOR_SYMBOL.rawValue)] = newValue } }
    }

    open var currencyDecimalSeparator: String! {
        get { format.symbol(UNUM_MONETARY_SEPARATOR_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_MONETARY_SEPARATOR_SYMBOL.rawValue)] = newValue } }
    }

    open var decimalSeparator: String! {
        get { format.symbol(UNUM_DECIMAL_SEPARATOR_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_DECIMAL_SEPARATOR_SYMBOL.rawValue)] = newValue } }
    }

    open var groupingSeparator: String! {
        get { format.symbol(UNUM_GROUPING_SEPARATOR_SYMBOL) }
        set { state.withLock { $0.settings.symbols[Int(UNUM_GROUPING_SEPARATOR_SYMBOL.rawValue)] = newValue } }
    }

    open var currencyCode: String! {
        get { format.text(UNUM_CURRENCY_CODE) }
        set { state.withLock { $0.settings.texts[Int(UNUM_CURRENCY_CODE.rawValue)] = newValue } }
    }

    open var positivePrefix: String! {
        get { format.text(UNUM_POSITIVE_PREFIX) }
        set { state.withLock { $0.settings.texts[Int(UNUM_POSITIVE_PREFIX.rawValue)] = newValue } }
    }

    open var negativePrefix: String! {
        get { format.text(UNUM_NEGATIVE_PREFIX) }
        set { state.withLock { $0.settings.texts[Int(UNUM_NEGATIVE_PREFIX.rawValue)] = newValue } }
    }

    open var positiveSuffix: String! {
        get { format.text(UNUM_POSITIVE_SUFFIX) }
        set { state.withLock { $0.settings.texts[Int(UNUM_POSITIVE_SUFFIX.rawValue)] = newValue } }
    }

    open var negativeSuffix: String! {
        get { format.text(UNUM_NEGATIVE_SUFFIX) }
        set { state.withLock { $0.settings.texts[Int(UNUM_NEGATIVE_SUFFIX.rawValue)] = newValue } }
    }

    open var paddingCharacter: String! {
        get { format.text(UNUM_PADDING_CHARACTER) }
        set { state.withLock { $0.settings.texts[Int(UNUM_PADDING_CHARACTER.rawValue)] = newValue } }
    }

    open var minimumIntegerDigits: Int {
        get { format.attribute(UNUM_MIN_INTEGER_DIGITS) }
        set { state.withLock { $0.settings.set(UNUM_MIN_INTEGER_DIGITS, newValue) } }
    }

    open var maximumIntegerDigits: Int {
        get { format.attribute(UNUM_MAX_INTEGER_DIGITS) }
        set { state.withLock { $0.settings.set(UNUM_MAX_INTEGER_DIGITS, newValue) } }
    }

    open var minimumFractionDigits: Int {
        get { format.attribute(UNUM_MIN_FRACTION_DIGITS) }
        set { state.withLock { $0.settings.set(UNUM_MIN_FRACTION_DIGITS, newValue) } }
    }

    open var maximumFractionDigits: Int {
        get { format.attribute(UNUM_MAX_FRACTION_DIGITS) }
        set { state.withLock { $0.settings.set(UNUM_MAX_FRACTION_DIGITS, newValue) } }
    }

    open var minimumSignificantDigits: Int {
        get { format.attribute(UNUM_MIN_SIGNIFICANT_DIGITS) }
        set { state.withLock { $0.settings.set(UNUM_MIN_SIGNIFICANT_DIGITS, newValue) } }
    }

    open var maximumSignificantDigits: Int {
        get { format.attribute(UNUM_MAX_SIGNIFICANT_DIGITS) }
        set { state.withLock { $0.settings.set(UNUM_MAX_SIGNIFICANT_DIGITS, newValue) } }
    }

    open var usesSignificantDigits: Bool {
        get { format.attribute(UNUM_SIGNIFICANT_DIGITS_USED) != 0 }
        set { state.withLock { $0.settings.set(UNUM_SIGNIFICANT_DIGITS_USED, newValue ? 1 : 0) } }
    }

    open var usesGroupingSeparator: Bool {
        get { format.attribute(UNUM_GROUPING_USED) != 0 }
        set { state.withLock { $0.settings.set(UNUM_GROUPING_USED, newValue ? 1 : 0) } }
    }

    open var alwaysShowsDecimalSeparator: Bool {
        get { format.attribute(UNUM_DECIMAL_ALWAYS_SHOWN) != 0 }
        set { state.withLock { $0.settings.set(UNUM_DECIMAL_ALWAYS_SHOWN, newValue ? 1 : 0) } }
    }

    open var groupingSize: Int {
        get { format.attribute(UNUM_GROUPING_SIZE) }
        set { state.withLock { $0.settings.set(UNUM_GROUPING_SIZE, newValue) } }
    }

    open var secondaryGroupingSize: Int {
        get { format.attribute(UNUM_SECONDARY_GROUPING_SIZE) }
        set { state.withLock { $0.settings.set(UNUM_SECONDARY_GROUPING_SIZE, newValue) } }
    }

    open var formatWidth: Int {
        get { format.attribute(UNUM_FORMAT_WIDTH) }
        set { state.withLock { $0.settings.set(UNUM_FORMAT_WIDTH, newValue) } }
    }

    @available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, *)
    open var minimumGroupingDigits: Int {
        get { format.attribute(UNUM_MINIMUM_GROUPING_DIGITS) }
        set { state.withLock { $0.settings.set(UNUM_MINIMUM_GROUPING_DIGITS, newValue) } }
    }

    private func setTextAttributes(_ attributes: [String: Any]?, for key: String) {
        var displaced = attributes
        state.withLock { swap(&$0.attributes[key], &displaced) }
        // Attribute values can reenter the formatter from deinit.
        withExtendedLifetime(displaced) {}
    }

    open var textAttributesForNegativeValues: [String: Any]? {
        get { state.withLock { $0.attributes["NegativeValues"] } }
        set { setTextAttributes(newValue, for: "NegativeValues") }
    }

    open var textAttributesForPositiveValues: [String: Any]? {
        get { state.withLock { $0.attributes["PositiveValues"] } }
        set { setTextAttributes(newValue, for: "PositiveValues") }
    }

    open var textAttributesForZero: [String: Any]? {
        get { state.withLock { $0.attributes["Zero"] } }
        set { setTextAttributes(newValue, for: "Zero") }
    }

    open var textAttributesForNil: [String: Any]? {
        get { state.withLock { $0.attributes["Nil"] } }
        set { setTextAttributes(newValue, for: "Nil") }
    }

    open var textAttributesForNotANumber: [String: Any]? {
        get { state.withLock { $0.attributes["NotANumber"] } }
        set { setTextAttributes(newValue, for: "NotANumber") }
    }

    open var textAttributesForPositiveInfinity: [String: Any]? {
        get { state.withLock { $0.attributes["PositiveInfinity"] } }
        set { setTextAttributes(newValue, for: "PositiveInfinity") }
    }

    open var textAttributesForNegativeInfinity: [String: Any]? {
        get { state.withLock { $0.attributes["NegativeInfinity"] } }
        set { setTextAttributes(newValue, for: "NegativeInfinity") }
    }
}
