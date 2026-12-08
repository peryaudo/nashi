// SPDX-License-Identifier: Apache-2.0
// The class DateFormatter and its enumerations Style and Behavior, from
// https://developer.apple.com/documentation/foundation/dateformatter and the pages of its members
// and cases (docs/spec/Foundation/DateFormatter.md, "Declarations"). Behavior.behavior10_0 is
// macOS-only and left out. The pages give no raw value of a case, so each enumeration conforms
// to RawRepresentable by hand and both of its members wait for the implementer. Only the coding
// members carry a selector, since Date, Locale, TimeZone and Calendar convert to no
// Objective-C object on the target.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
internal import NashiRuntime

@objc(NSDateFormatter)
open class DateFormatter: Formatter, @unchecked Sendable {
    public enum Style: RawRepresentable, Sendable {
        case none
        case short
        case medium
        case long
        case full

        public init?(rawValue: UInt) {
            nashiUnimplemented("DateFormatter.Style.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("DateFormatter.Style.rawValue")
        }
    }

    public enum Behavior: RawRepresentable, Sendable {
        case `default`
        case behavior10_4

        public init?(rawValue: UInt) {
            nashiUnimplemented("DateFormatter.Behavior.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("DateFormatter.Behavior.rawValue")
        }
    }

    public override init() {
        nashiUnimplemented("DateFormatter.init()")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("DateFormatter.init(coder:)")
    }

    @objc(encodeWithCoder:)
    open override func encode(with coder: NSCoder) {
        nashiUnimplemented("DateFormatter.encode(with:)")
    }

    open override func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("DateFormatter.copy(with:)")
    }

    open func string(from date: Date) -> String {
        nashiUnimplemented("DateFormatter.string(from:)")
    }

    open func date(from string: String) -> Date? {
        nashiUnimplemented("DateFormatter.date(from:)")
    }

    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, range rangep: UnsafeMutablePointer<NSRange>?) throws {
        nashiUnimplemented("DateFormatter.getObjectValue(_:for:range:)")
    }

    open class func localizedString(from date: Date, dateStyle dstyle: DateFormatter.Style, timeStyle tstyle: DateFormatter.Style) -> String {
        nashiUnimplemented("DateFormatter.localizedString(from:dateStyle:timeStyle:)")
    }

    open func setLocalizedDateFormatFromTemplate(_ dateFormatTemplate: String) {
        nashiUnimplemented("DateFormatter.setLocalizedDateFormatFromTemplate(_:)")
    }

    open class func dateFormat(fromTemplate tmplate: String, options opts: Int, locale: Locale?) -> String? {
        nashiUnimplemented("DateFormatter.dateFormat(fromTemplate:options:locale:)")
    }

    open class var defaultFormatterBehavior: DateFormatter.Behavior {
        get { nashiUnimplemented("DateFormatter.defaultFormatterBehavior") }
        set { nashiUnimplemented("DateFormatter.defaultFormatterBehavior") }
    }

    open var dateStyle: DateFormatter.Style {
        get { nashiUnimplemented("DateFormatter.dateStyle") }
        set { nashiUnimplemented("DateFormatter.dateStyle") }
    }

    open var timeStyle: DateFormatter.Style {
        get { nashiUnimplemented("DateFormatter.timeStyle") }
        set { nashiUnimplemented("DateFormatter.timeStyle") }
    }

    open var dateFormat: String! {
        get { nashiUnimplemented("DateFormatter.dateFormat") }
        set { nashiUnimplemented("DateFormatter.dateFormat") }
    }

    open var formattingContext: Formatter.Context {
        get { nashiUnimplemented("DateFormatter.formattingContext") }
        set { nashiUnimplemented("DateFormatter.formattingContext") }
    }

    open var calendar: Calendar! {
        get { nashiUnimplemented("DateFormatter.calendar") }
        set { nashiUnimplemented("DateFormatter.calendar") }
    }

    open var defaultDate: Date? {
        get { nashiUnimplemented("DateFormatter.defaultDate") }
        set { nashiUnimplemented("DateFormatter.defaultDate") }
    }

    open var locale: Locale! {
        get { nashiUnimplemented("DateFormatter.locale") }
        set { nashiUnimplemented("DateFormatter.locale") }
    }

    private var zone: TimeZone?

    /// Reads `NSTimeZone.default` as it is at each read until a zone is set, and again once `nil`
    /// is set (docs/spec/Foundation/Date.md, A23).
    open var timeZone: TimeZone! {
        get { zone ?? TimeZone._default }
        set { zone = newValue }
    }

    open var twoDigitStartDate: Date? {
        get { nashiUnimplemented("DateFormatter.twoDigitStartDate") }
        set { nashiUnimplemented("DateFormatter.twoDigitStartDate") }
    }

    open var gregorianStartDate: Date? {
        get { nashiUnimplemented("DateFormatter.gregorianStartDate") }
        set { nashiUnimplemented("DateFormatter.gregorianStartDate") }
    }

    open var formatterBehavior: DateFormatter.Behavior {
        get { nashiUnimplemented("DateFormatter.formatterBehavior") }
        set { nashiUnimplemented("DateFormatter.formatterBehavior") }
    }

    open var isLenient: Bool {
        get { nashiUnimplemented("DateFormatter.isLenient") }
        set { nashiUnimplemented("DateFormatter.isLenient") }
    }

    open var doesRelativeDateFormatting: Bool {
        get { nashiUnimplemented("DateFormatter.doesRelativeDateFormatting") }
        set { nashiUnimplemented("DateFormatter.doesRelativeDateFormatting") }
    }

    open var generatesCalendarDates: Bool {
        get { nashiUnimplemented("DateFormatter.generatesCalendarDates") }
        set { nashiUnimplemented("DateFormatter.generatesCalendarDates") }
    }

    open var amSymbol: String! {
        get { nashiUnimplemented("DateFormatter.amSymbol") }
        set { nashiUnimplemented("DateFormatter.amSymbol") }
    }

    open var pmSymbol: String! {
        get { nashiUnimplemented("DateFormatter.pmSymbol") }
        set { nashiUnimplemented("DateFormatter.pmSymbol") }
    }

    open var weekdaySymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.weekdaySymbols") }
        set { nashiUnimplemented("DateFormatter.weekdaySymbols") }
    }

    open var shortWeekdaySymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.shortWeekdaySymbols") }
        set { nashiUnimplemented("DateFormatter.shortWeekdaySymbols") }
    }

    open var veryShortWeekdaySymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.veryShortWeekdaySymbols") }
        set { nashiUnimplemented("DateFormatter.veryShortWeekdaySymbols") }
    }

    open var standaloneWeekdaySymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.standaloneWeekdaySymbols") }
        set { nashiUnimplemented("DateFormatter.standaloneWeekdaySymbols") }
    }

    open var shortStandaloneWeekdaySymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.shortStandaloneWeekdaySymbols") }
        set { nashiUnimplemented("DateFormatter.shortStandaloneWeekdaySymbols") }
    }

    open var veryShortStandaloneWeekdaySymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.veryShortStandaloneWeekdaySymbols") }
        set { nashiUnimplemented("DateFormatter.veryShortStandaloneWeekdaySymbols") }
    }

    open var monthSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.monthSymbols") }
        set { nashiUnimplemented("DateFormatter.monthSymbols") }
    }

    open var shortMonthSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.shortMonthSymbols") }
        set { nashiUnimplemented("DateFormatter.shortMonthSymbols") }
    }

    open var veryShortMonthSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.veryShortMonthSymbols") }
        set { nashiUnimplemented("DateFormatter.veryShortMonthSymbols") }
    }

    open var standaloneMonthSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.standaloneMonthSymbols") }
        set { nashiUnimplemented("DateFormatter.standaloneMonthSymbols") }
    }

    open var shortStandaloneMonthSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.shortStandaloneMonthSymbols") }
        set { nashiUnimplemented("DateFormatter.shortStandaloneMonthSymbols") }
    }

    open var veryShortStandaloneMonthSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.veryShortStandaloneMonthSymbols") }
        set { nashiUnimplemented("DateFormatter.veryShortStandaloneMonthSymbols") }
    }

    open var quarterSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.quarterSymbols") }
        set { nashiUnimplemented("DateFormatter.quarterSymbols") }
    }

    open var shortQuarterSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.shortQuarterSymbols") }
        set { nashiUnimplemented("DateFormatter.shortQuarterSymbols") }
    }

    open var standaloneQuarterSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.standaloneQuarterSymbols") }
        set { nashiUnimplemented("DateFormatter.standaloneQuarterSymbols") }
    }

    open var shortStandaloneQuarterSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.shortStandaloneQuarterSymbols") }
        set { nashiUnimplemented("DateFormatter.shortStandaloneQuarterSymbols") }
    }

    open var eraSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.eraSymbols") }
        set { nashiUnimplemented("DateFormatter.eraSymbols") }
    }

    open var longEraSymbols: [String]! {
        get { nashiUnimplemented("DateFormatter.longEraSymbols") }
        set { nashiUnimplemented("DateFormatter.longEraSymbols") }
    }
}
