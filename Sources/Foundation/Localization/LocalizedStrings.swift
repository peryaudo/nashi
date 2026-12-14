// SPDX-License-Identifier: Apache-2.0
// Foundation/LocalizedStrings. See docs/spec/Foundation/LocalizedStrings.md for the public behavior.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension Bundle {
    @objc(localizedStringForKey:value:table:)
    open func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        nashiUnimplemented("Bundle.localizedString(forKey:value:table:)")
    }
}

public func NSLocalizedString(_ key: String, tableName: String? = nil, bundle: Bundle = Bundle.main, value: String = "", comment: String) -> String {
    nashiUnimplemented("NSLocalizedString(_:tableName:bundle:value:comment:)")
}

extension String {
    public init(localized keyAndValue: String.LocalizationValue, table: String? = nil, bundle: Bundle? = nil, locale: Locale = .current, comment: StaticString? = nil) {
        nashiUnimplemented("String.init(localized:table:bundle:locale:comment:)")
    }

    public init(localized key: StaticString, defaultValue: String.LocalizationValue, table: String? = nil, bundle: Bundle? = nil, locale: Locale = .current, comment: StaticString? = nil) {
        nashiUnimplemented("String.init(localized:defaultValue:table:bundle:locale:comment:)")
    }

    public init(localized resource: LocalizedStringResource) {
        nashiUnimplemented("String.init(localized:)")
    }

    public struct LocalizationValue: Equatable, Codable, ExpressibleByStringInterpolation, Sendable {
        public init(_ value: String) {
            nashiUnimplemented("String.LocalizationValue.init(_:)")
        }

        public init(stringLiteral value: String) {
            nashiUnimplemented("String.LocalizationValue.init(stringLiteral:)")
        }

        public init(stringInterpolation: String.LocalizationValue.StringInterpolation) {
            nashiUnimplemented("String.LocalizationValue.init(stringInterpolation:)")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("String.LocalizationValue.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("String.LocalizationValue.encode(to:)")
        }

        public static func == (a: String.LocalizationValue, b: String.LocalizationValue) -> Bool {
            nashiUnimplemented("String.LocalizationValue.==(_:_:)")
        }

        public struct StringInterpolation: StringInterpolationProtocol {
            public init(literalCapacity: Int, interpolationCount: Int) {
                nashiUnimplemented("String.LocalizationValue.StringInterpolation.init(literalCapacity:interpolationCount:)")
            }

            public mutating func appendLiteral(_ literal: String) {
                nashiUnimplemented("String.LocalizationValue.StringInterpolation.appendLiteral(_:)")
            }
        }
    }
}

public protocol CustomLocalizedStringResourceConvertible {
    var localizedStringResource: LocalizedStringResource { get }
}

public struct LocalizedStringResource: CustomLocalizedStringResourceConvertible, Codable, Equatable, ExpressibleByStringInterpolation, Sendable {
    public enum BundleDescription: @unchecked Sendable {
        case main
        case atURL(URL)
        case forClass(AnyClass)
    }

    public init(_ keyAndValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: LocalizedStringResource.BundleDescription = .main, comment: StaticString? = nil) {
        nashiUnimplemented("LocalizedStringResource.init(_:table:locale:bundle:comment:)")
    }

    public init(_ keyAndValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: Bundle, comment: StaticString? = nil) {
        nashiUnimplemented("LocalizedStringResource.init(_:table:locale:bundle:comment:)")
    }

    public init(_ key: StaticString, defaultValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: LocalizedStringResource.BundleDescription = .main, comment: StaticString? = nil) {
        nashiUnimplemented("LocalizedStringResource.init(_:defaultValue:table:locale:bundle:comment:)")
    }

    public init(_ key: StaticString, defaultValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: Bundle, comment: StaticString? = nil) {
        nashiUnimplemented("LocalizedStringResource.init(_:defaultValue:table:locale:bundle:comment:)")
    }

    public init(stringLiteral value: String) {
        nashiUnimplemented("LocalizedStringResource.init(stringLiteral:)")
    }

    public init(stringInterpolation: String.LocalizationValue.StringInterpolation) {
        nashiUnimplemented("LocalizedStringResource.init(stringInterpolation:)")
    }

    public var key: String {
        nashiUnimplemented("LocalizedStringResource.key")
    }

    public var defaultValue: String.LocalizationValue {
        nashiUnimplemented("LocalizedStringResource.defaultValue")
    }

    public var table: String? {
        nashiUnimplemented("LocalizedStringResource.table")
    }

    public var bundle: LocalizedStringResource.BundleDescription {
        nashiUnimplemented("LocalizedStringResource.bundle")
    }

    public var locale: Locale {
        get { nashiUnimplemented("LocalizedStringResource.locale") }
        set { nashiUnimplemented("LocalizedStringResource.locale") }
    }

    public var localizedStringResource: LocalizedStringResource {
        nashiUnimplemented("LocalizedStringResource.localizedStringResource")
    }

    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("LocalizedStringResource.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("LocalizedStringResource.encode(to:)")
    }

    public static func == (a: LocalizedStringResource, b: LocalizedStringResource) -> Bool {
        nashiUnimplemented("LocalizedStringResource.==(_:_:)")
    }
}
