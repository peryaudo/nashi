// SPDX-License-Identifier: Apache-2.0
// The calendar that _CalendarICU (swift-foundation, Calendar_ICU.swift) drives: ICU's own for
// every identifier the toolchain's ICU computes as iOS does, the engine in ThirdParty/icu
// for the Hindu and Vietnamese calendars. _CalendarICU makes the
// same ucal_* calls on either: the overloads below take the engine in place of the UCalendar.
// These files are compiled into FoundationInternationalization (Sources/ObjCRuntime/build-frameworks),
// whose package-internal declarations they use.

#if canImport(FoundationEssentials)
import FoundationEssentials
#endif

internal import _FoundationICU

#if !FOUNDATION_FRAMEWORK
/// The repeated-day field of the ICU of iOS; the toolchain's ICU has 24 fields and no such one.
let UCAL_IS_REPEATED_DAY = UCalendarDateFields(rawValue: 24)
#endif

/// The field index of the repeated-day flag in the ICU of iOS, which the toolchain's ICU lacks.
let _nashiRepeatedDayField: Int32 = 24

protocol _UCalendarEngine: AnyObject {
    /// The UCalendar whose time zone is the calendar's, for the transitions of the zone.
    var zoneCalendar: UnsafeMutablePointer<UCalendar?> { get }
    func get(_ field: UCalendarDateFields, _ status: inout UErrorCode) -> Int32
    func set(_ field: UCalendarDateFields, _ value: Int32)
    func clear()
    func limit(_ field: UCalendarDateFields, _ type: UCalendarLimitType, _ status: inout UErrorCode) -> Int32
    func fieldDifference(_ target: UDate, _ field: UCalendarDateFields, _ status: inout UErrorCode) -> Int32
    func add(_ field: UCalendarDateFields, _ amount: Int32, _ status: inout UErrorCode)
    func roll(_ field: UCalendarDateFields, _ amount: Int32, _ status: inout UErrorCode)
    func setMillis(_ date: UDate, _ status: inout UErrorCode)
    func getMillis(_ status: inout UErrorCode) -> UDate
    func isWeekend(_ date: UDate, _ status: inout UErrorCode) -> Bool
    func attribute(_ attribute: UCalendarAttribute) -> Int32
    func setAttribute(_ attribute: UCalendarAttribute, _ value: Int32)
}

/// The calendars supplied by ThirdParty/icu share the zone and week data of a Gregorian calendar.
func _calendarEngine(identifier: Calendar.Identifier, open: (Calendar.Identifier) -> UnsafeMutablePointer<UCalendar?>) -> any _UCalendarEngine {
    if identifier == .vietnamese {
        return _AppleCalendarEngine(rules: .vietnamese, zone: _CalendarZone(open(.gregorian)))
    }
    if let rules = _HinduCalendarRules(identifier: identifier.cfCalendarIdentifier) {
        return _AppleCalendarEngine(rules: .hindu(rules), zone: _CalendarZone(open(.gregorian)))
    }
    return _ICUCalendarEngine(open(identifier))
}

final class _ICUCalendarEngine: _UCalendarEngine {
    let ucalendar: UnsafeMutablePointer<UCalendar?>

    init(_ ucalendar: UnsafeMutablePointer<UCalendar?>) {
        self.ucalendar = ucalendar
    }

    deinit {
        ucal_close(ucalendar)
    }

    var zoneCalendar: UnsafeMutablePointer<UCalendar?> { ucalendar }

    private static func isICUField(_ field: UCalendarDateFields) -> Bool {
        field.rawValue < UCAL_FIELD_COUNT.rawValue
    }

    func get(_ field: UCalendarDateFields, _ status: inout UErrorCode) -> Int32 {
        // The ICU of iOS answers 0 for the repeated-day field of its other calendars.
        guard Self.isICUField(field) else { return 0 }
        return ucal_get(ucalendar, field, &status)
    }

    func set(_ field: UCalendarDateFields, _ value: Int32) {
        guard Self.isICUField(field) else { return }
        ucal_set(ucalendar, field, value)
    }

    func clear() { ucal_clear(ucalendar) }

    func limit(_ field: UCalendarDateFields, _ type: UCalendarLimitType, _ status: inout UErrorCode) -> Int32 {
        ucal_getLimit(ucalendar, field, type, &status)
    }

    func fieldDifference(_ target: UDate, _ field: UCalendarDateFields, _ status: inout UErrorCode) -> Int32 {
        ucal_getFieldDifference(ucalendar, target, field, &status)
    }

    func add(_ field: UCalendarDateFields, _ amount: Int32, _ status: inout UErrorCode) {
        ucal_add(ucalendar, field, amount, &status)
    }

    func roll(_ field: UCalendarDateFields, _ amount: Int32, _ status: inout UErrorCode) {
        ucal_roll(ucalendar, field, amount, &status)
    }

    func setMillis(_ date: UDate, _ status: inout UErrorCode) { ucal_setMillis(ucalendar, date, &status) }
    func getMillis(_ status: inout UErrorCode) -> UDate { ucal_getMillis(ucalendar, &status) }
    func isWeekend(_ date: UDate, _ status: inout UErrorCode) -> Bool { ucal_isWeekend(ucalendar, date, &status).boolValue }
    func attribute(_ attribute: UCalendarAttribute) -> Int32 { ucal_getAttribute(ucalendar, attribute) }
    func setAttribute(_ attribute: UCalendarAttribute, _ value: Int32) { ucal_setAttribute(ucalendar, attribute, value) }
}

final class _AppleCalendarEngine: _UCalendarEngine {
    private var calendar: _AppleICUCalendar

    init(rules: _AppleCalendarRules, zone: _CalendarZone) {
        calendar = _AppleICUCalendar(rules: rules, zone: zone)
        calendar.clear()
    }

    var zoneCalendar: UnsafeMutablePointer<UCalendar?> { calendar.zone.ucalendar }

    private static func index(_ field: UCalendarDateFields, _ status: inout UErrorCode) -> Int? {
        let index = Int(field.rawValue)
        guard index >= 0 && index <= Int(_nashiRepeatedDayField) else {
            status = U_ILLEGAL_ARGUMENT_ERROR
            return nil
        }
        return index
    }

    func get(_ field: UCalendarDateFields, _ status: inout UErrorCode) -> Int32 {
        guard status.isSuccess else { return -1 }
        guard let index = Self.index(field, &status) else { return -1 }
        return Int32(truncatingIfNeeded: calendar.get(index, &status))
    }

    func set(_ field: UCalendarDateFields, _ value: Int32) {
        var ignored = U_ZERO_ERROR
        guard let index = Self.index(field, &ignored) else { return }
        calendar.set(index, Int(value))
    }

    func clear() { calendar.clear() }

    func limit(_ field: UCalendarDateFields, _ type: UCalendarLimitType, _ status: inout UErrorCode) -> Int32 {
        guard status.isSuccess else { return -1 }
        guard let index = Self.index(field, &status) else { return -1 }
        return Int32(truncatingIfNeeded: calendar.limit(index, type, &status))
    }

    func fieldDifference(_ target: UDate, _ field: UCalendarDateFields, _ status: inout UErrorCode) -> Int32 {
        guard status.isSuccess else { return 0 }
        guard let index = Self.index(field, &status) else { return 0 }
        return Int32(truncatingIfNeeded: calendar.fieldDifference(target, index, &status))
    }

    func add(_ field: UCalendarDateFields, _ amount: Int32, _ status: inout UErrorCode) {
        guard status.isSuccess, let index = Self.index(field, &status) else { return }
        calendar.add(index, Int(amount), &status)
    }

    func roll(_ field: UCalendarDateFields, _ amount: Int32, _ status: inout UErrorCode) {
        guard status.isSuccess, let index = Self.index(field, &status) else { return }
        calendar.roll(index, Int(amount), &status)
    }

    func setMillis(_ date: UDate, _ status: inout UErrorCode) { calendar.setTimeInMillis(date, &status) }
    func getMillis(_ status: inout UErrorCode) -> UDate { calendar.getTimeInMillis(&status) }
    func isWeekend(_ date: UDate, _ status: inout UErrorCode) -> Bool { calendar.zone.isWeekend(date, &status) }
    func attribute(_ attribute: UCalendarAttribute) -> Int32 { Int32(calendar.zone.attribute(attribute)) }
    func setAttribute(_ attribute: UCalendarAttribute, _ value: Int32) { calendar.zone.setAttribute(attribute, value) }
}

// MARK: The ucal_* calls of _CalendarICU on an engine

func ucal_get(_ engine: any _UCalendarEngine, _ field: UCalendarDateFields, _ status: UnsafeMutablePointer<UErrorCode>) -> Int32 {
    guard status.pointee.isSuccess else { return -1 }
    return engine.get(field, &status.pointee)
}

func ucal_set(_ engine: any _UCalendarEngine, _ field: UCalendarDateFields, _ value: Int32) {
    engine.set(field, value)
}

func ucal_clear(_ engine: any _UCalendarEngine) {
    engine.clear()
}

func ucal_close(_ engine: any _UCalendarEngine) {
    // The engine closes its UCalendars when it is released.
}

func ucal_getLimit(_ engine: any _UCalendarEngine, _ field: UCalendarDateFields, _ type: UCalendarLimitType, _ status: UnsafeMutablePointer<UErrorCode>) -> Int32 {
    guard status.pointee.isSuccess else { return -1 }
    return engine.limit(field, type, &status.pointee)
}

func ucal_getFieldDifference(_ engine: any _UCalendarEngine, _ target: UDate, _ field: UCalendarDateFields, _ status: UnsafeMutablePointer<UErrorCode>) -> Int32 {
    guard status.pointee.isSuccess else { return 0 }
    return engine.fieldDifference(target, field, &status.pointee)
}

func ucal_add(_ engine: any _UCalendarEngine, _ field: UCalendarDateFields, _ amount: Int32, _ status: UnsafeMutablePointer<UErrorCode>) {
    guard status.pointee.isSuccess else { return }
    engine.add(field, amount, &status.pointee)
}

func ucal_roll(_ engine: any _UCalendarEngine, _ field: UCalendarDateFields, _ amount: Int32, _ status: UnsafeMutablePointer<UErrorCode>) {
    guard status.pointee.isSuccess else { return }
    engine.roll(field, amount, &status.pointee)
}

func ucal_setMillis(_ engine: any _UCalendarEngine, _ date: UDate, _ status: UnsafeMutablePointer<UErrorCode>) {
    guard status.pointee.isSuccess else { return }
    engine.setMillis(date, &status.pointee)
}

func ucal_getMillis(_ engine: any _UCalendarEngine, _ status: UnsafeMutablePointer<UErrorCode>) -> UDate {
    guard status.pointee.isSuccess else { return 0 }
    return engine.getMillis(&status.pointee)
}

func ucal_isWeekend(_ engine: any _UCalendarEngine, _ date: UDate, _ status: UnsafeMutablePointer<UErrorCode>) -> UBool {
    guard status.pointee.isSuccess else { return UBool.false }
    return engine.isWeekend(date, &status.pointee) ? UBool.true : UBool.false
}

func ucal_getAttribute(_ engine: any _UCalendarEngine, _ attribute: UCalendarAttribute) -> Int32 {
    engine.attribute(attribute)
}

func ucal_setAttribute(_ engine: any _UCalendarEngine, _ attribute: UCalendarAttribute, _ value: Int32) {
    engine.setAttribute(attribute, value)
}
