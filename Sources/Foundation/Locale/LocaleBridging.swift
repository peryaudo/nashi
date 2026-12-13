// SPDX-License-Identifier: Apache-2.0
// What `Locale` has in Apple's Foundation and swift-foundation leaves to the framework build
// (docs/spec/Foundation/Locale.md, "Declarations"): from
// https://developer.apple.com/documentation/foundation/locale the conformance to
// `ReferenceConvertible`, `exemplarCharacterSet`, the three lists of ISO codes,
// `components(fromIdentifier:)` and the two language directions; and the four requirements of
// `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/Locale/Locale_ObjC.swift
// declares them.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension Locale: ReferenceConvertible {
    public typealias ReferenceType = NSLocale

    public func _bridgeToObjectiveC() -> NSLocale {
        nashiUnimplemented("Locale._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSLocale, result: inout Locale?) {
        nashiUnimplemented("Locale._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSLocale, result: inout Locale?) -> Bool {
        nashiUnimplemented("Locale._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSLocale?) -> Locale {
        nashiUnimplemented("Locale._unconditionallyBridgeFromObjectiveC(_:)")
    }
}

extension Locale {
    public var exemplarCharacterSet: CharacterSet? {
        nashiUnimplemented("Locale.exemplarCharacterSet")
    }

    @available(iOS, deprecated: 16.0)
    public static var isoLanguageCodes: [String] {
        nashiUnimplemented("Locale.isoLanguageCodes")
    }

    @available(iOS, deprecated: 16.0)
    public static var isoRegionCodes: [String] {
        nashiUnimplemented("Locale.isoRegionCodes")
    }

    @available(iOS, deprecated: 16.0)
    public static var isoCurrencyCodes: [String] {
        nashiUnimplemented("Locale.isoCurrencyCodes")
    }

    @available(iOS, deprecated: 16.0)
    public static func components(fromIdentifier string: String) -> [String: String] {
        nashiUnimplemented("Locale.components(fromIdentifier:)")
    }

    @available(iOS, deprecated: 16.0)
    public static func characterDirection(forLanguage isoLangCode: String) -> Locale.LanguageDirection {
        nashiUnimplemented("Locale.characterDirection(forLanguage:)")
    }

    @available(iOS, deprecated: 16.0)
    public static func lineDirection(forLanguage isoLangCode: String) -> Locale.LanguageDirection {
        nashiUnimplemented("Locale.lineDirection(forLanguage:)")
    }
}
