// SPDX-License-Identifier: Apache-2.0
// Foundation/LocalizedStrings. See docs/spec/Foundation/LocalizedStrings.md for the public behavior.

import FoundationEssentials
internal import NashiRuntime

public func NSLocalizedString(_ key: String, tableName: String? = nil, bundle: Bundle = Bundle.main, value: String = "", comment: String) -> String {
    bundle.localizedString(forKey: key, value: value, table: tableName)
}

extension String {
    public init(localized keyAndValue: String.LocalizationValue, table: String? = nil, bundle: Bundle? = nil, locale: Locale = .current, comment: StaticString? = nil) {
        self = (bundle ?? .main).localizedString(forKey: keyAndValue.key, value: nil, table: table)
    }

    public init(localized key: StaticString, defaultValue: String.LocalizationValue, table: String? = nil, bundle: Bundle? = nil, locale: Locale = .current, comment: StaticString? = nil) {
        self = (bundle ?? .main).localizedString(forKey: key.description, value: defaultValue.key, table: table)
    }

    public init(localized resource: LocalizedStringResource) {
        let fallback = resource.defaultValue.key
        guard let bundle = resource.bundle.resolvedBundle else {
            self = fallback.isEmpty ? resource.key : fallback
            return
        }
        self = bundle.localizedString(forKey: resource.key, value: fallback, table: resource.table, locale: resource.locale)
    }

    public struct LocalizationValue: Equatable, Codable, ExpressibleByStringInterpolation, Sendable {
        private let arguments: [Never] = []
        fileprivate let key: String

        public init(_ value: String) {
            key = value
        }

        public init(stringLiteral value: String) {
            self.init(value)
        }

        public init(stringInterpolation: String.LocalizationValue.StringInterpolation) {
            self.init(stringInterpolation.text)
        }

        private enum CodingKeys: String, CodingKey {
            case arguments, key
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let arguments = try container.nestedUnkeyedContainer(forKey: .arguments)
            guard arguments.isAtEnd else {
                throw DecodingError.dataCorruptedError(forKey: .arguments, in: container,
                                                       debugDescription: "Interpolated localization values are unsupported")
            }
            key = try container.decode(String.self, forKey: .key)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            _ = container.nestedUnkeyedContainer(forKey: .arguments)
            try container.encode(key, forKey: .key)
        }

        public static func == (a: String.LocalizationValue, b: String.LocalizationValue) -> Bool {
            a.key == b.key
        }

        public struct StringInterpolation: StringInterpolationProtocol {
            fileprivate var text = ""

            public init(literalCapacity: Int, interpolationCount: Int) {
                // The capacities are allocation hints.
            }

            public mutating func appendLiteral(_ literal: String) {
                text += literal
            }

            // Swift requires an appendInterpolation declaration to validate the conformance.
            @_spi(CompilerSupport)
            @available(*, unavailable, message: "Interpolated localization values are unsupported")
            public mutating func appendInterpolation(_ values: Never...) {
                nashiUnimplemented("String.LocalizationValue.StringInterpolation.appendInterpolation")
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

        fileprivate var url: URL {
            switch self {
            case .main: Bundle.main.bundleURL
            case .atURL(let url): url
            case .forClass(let type): Bundle(for: type).bundleURL
            }
        }

        fileprivate var resolvedBundle: Bundle? {
            Bundle(url: url)
        }
    }

    public let key: String
    public let defaultValue: String.LocalizationValue
    public let table: String?
    public let bundle: LocalizedStringResource.BundleDescription
    public var locale: Locale

    private init(key: String, defaultValue: String.LocalizationValue, table: String?, locale: Locale,
                 bundle: LocalizedStringResource.BundleDescription) {
        let url = bundle.url
        precondition(url.isFileURL, "The bundle URL must be a file URL")
        self.key = key
        self.defaultValue = defaultValue
        self.table = table
        self.locale = locale
        self.bundle = .atURL(url)
    }

    public init(_ keyAndValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: LocalizedStringResource.BundleDescription = .main, comment: StaticString? = nil) {
        self.init(key: keyAndValue.key, defaultValue: keyAndValue, table: table, locale: locale, bundle: bundle)
    }

    public init(_ keyAndValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: Bundle, comment: StaticString? = nil) {
        self.init(keyAndValue, table: table, locale: locale, bundle: .atURL(bundle.bundleURL), comment: comment)
    }

    public init(_ key: StaticString, defaultValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: LocalizedStringResource.BundleDescription = .main, comment: StaticString? = nil) {
        self.init(key: key.description, defaultValue: defaultValue, table: table, locale: locale, bundle: bundle)
    }

    public init(_ key: StaticString, defaultValue: String.LocalizationValue, table: String? = nil, locale: Locale = .current, bundle: Bundle, comment: StaticString? = nil) {
        self.init(key, defaultValue: defaultValue, table: table, locale: locale, bundle: .atURL(bundle.bundleURL), comment: comment)
    }

    public init(stringLiteral value: String) {
        self.init(String.LocalizationValue(value))
    }

    public init(stringInterpolation: String.LocalizationValue.StringInterpolation) {
        self.init(String.LocalizationValue(stringInterpolation: stringInterpolation))
    }

    public var localizedStringResource: LocalizedStringResource { self }

    private enum CodingKeys: String, CodingKey {
        case key, defaultValue, table, bundleURL, locale
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let urlText = try container.decode(String.self, forKey: .bundleURL)
        guard let url = URL(string: urlText), url.isFileURL else {
            throw DecodingError.dataCorruptedError(forKey: .bundleURL, in: container,
                                                   debugDescription: "The bundle URL must be a file URL")
        }
        self.init(key: try container.decode(String.self, forKey: .key),
                  defaultValue: try container.decode(String.LocalizationValue.self, forKey: .defaultValue),
                  table: try container.decodeIfPresent(String.self, forKey: .table),
                  locale: try container.decode(Locale.self, forKey: .locale),
                  bundle: .atURL(url))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(key, forKey: .key)
        try container.encode(defaultValue, forKey: .defaultValue)
        try container.encodeIfPresent(table, forKey: .table)
        try container.encode(bundle.url.absoluteString, forKey: .bundleURL)
        try container.encode(locale, forKey: .locale)
    }

    public static func == (a: LocalizedStringResource, b: LocalizedStringResource) -> Bool {
        a.key == b.key && a.defaultValue == b.defaultValue && a.table == b.table
            && a.bundle.url == b.bundle.url && a.locale == b.locale
    }
}
