// SPDX-License-Identifier: Apache-2.0
// The JSON decoder class and its four strategy enumerations, declared from
// https://developer.apple.com/documentation/foundation/jsondecoder and the pages of its members
// (docs/spec/Foundation/JSONDecoder.md, "What Nashi declares"). The class is declared in the
// module Foundation, over the class of the same name that the module exports from
// swift-foundation: outside Apple's framework build that class has no case `formatted(_:)`,
// whose payload is a class of this module. The decoder hands every setting and every decode to a
// decoder of swift-foundation, and keeps the date strategy as it was set: `formatted(_:)` reaches
// that decoder as a `custom` function that does what swift-foundation's framework build does for
// the case: `parsed(by:)` is adapted from the case `formatted` of
// Sources/FoundationEssentials/JSON/JSONDecoder.swift of swiftlang/swift-foundation, the vendored
// release (THIRD_PARTY_NOTICES.md).

import FoundationEssentials

@available(iOS 8.0, *)
open class JSONDecoder {
    public enum DateDecodingStrategy: Sendable {
        case deferredToDate
        case secondsSince1970
        case millisecondsSince1970
        @available(iOS 10.0, *)
        case iso8601
        case formatted(DateFormatter)
        @preconcurrency
        case custom(@Sendable (any Decoder) throws -> Date)
    }

    public enum DataDecodingStrategy: Sendable {
        case deferredToData
        case base64
        @preconcurrency
        case custom(@Sendable (any Decoder) throws -> Data)
    }

    public enum NonConformingFloatDecodingStrategy: Sendable {
        case `throw`
        case convertFromString(positiveInfinity: String, negativeInfinity: String, nan: String)
    }

    public enum KeyDecodingStrategy: Sendable {
        case useDefaultKeys
        case convertFromSnakeCase
        @preconcurrency
        case custom(@Sendable ([any CodingKey]) -> any CodingKey)
    }

    private let essential = FoundationEssentials.JSONDecoder()
    private let monitor = ThreadingMonitor()
    private var dateStrategy = DateDecodingStrategy.deferredToDate
    private var dataStrategy = DataDecodingStrategy.base64
    private var floatStrategy = NonConformingFloatDecodingStrategy.throw
    private var keyStrategy = KeyDecodingStrategy.useDefaultKeys

    open var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy {
        get { monitor.held { dateStrategy } }
        set {
            // The replaced strategies are released once the monitor is left (R69).
            let replaced = monitor.held { () -> (JSONDecoder.DateDecodingStrategy, FoundationEssentials.JSONDecoder.DateDecodingStrategy) in
                let replaced = (dateStrategy, essential.dateDecodingStrategy)
                dateStrategy = newValue
                essential.dateDecodingStrategy = switch newValue {
                case .deferredToDate: .deferredToDate
                case .secondsSince1970: .secondsSince1970
                case .millisecondsSince1970: .millisecondsSince1970
                case .iso8601: .iso8601
                case .formatted(let formatter): Self.parsed(by: formatter)
                case .custom(let function): .custom(function)
                }
                return replaced
            }
            withExtendedLifetime(replaced) {}
        }
    }

    open var dataDecodingStrategy: JSONDecoder.DataDecodingStrategy {
        get { monitor.held { dataStrategy } }
        set {
            // The replaced strategies are released once the monitor is left (R69).
            let replaced = monitor.held { () -> (JSONDecoder.DataDecodingStrategy, FoundationEssentials.JSONDecoder.DataDecodingStrategy) in
                let replaced = (dataStrategy, essential.dataDecodingStrategy)
                dataStrategy = newValue
                essential.dataDecodingStrategy = switch newValue {
                case .deferredToData: .deferredToData
                case .base64: .base64
                case .custom(let function): .custom(function)
                }
                return replaced
            }
            withExtendedLifetime(replaced) {}
        }
    }

    open var nonConformingFloatDecodingStrategy: JSONDecoder.NonConformingFloatDecodingStrategy {
        get { monitor.held { floatStrategy } }
        set {
            monitor.held {
                floatStrategy = newValue
                essential.nonConformingFloatDecodingStrategy = switch newValue {
                case .throw: .throw
                case .convertFromString(let positiveInfinity, let negativeInfinity, let nan):
                    .convertFromString(positiveInfinity: positiveInfinity, negativeInfinity: negativeInfinity, nan: nan)
                }
            }
        }
    }

    open var keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy {
        get { monitor.held { keyStrategy } }
        set {
            // The replaced strategies are released once the monitor is left (R69).
            let replaced = monitor.held { () -> (JSONDecoder.KeyDecodingStrategy, FoundationEssentials.JSONDecoder.KeyDecodingStrategy) in
                let replaced = (keyStrategy, essential.keyDecodingStrategy)
                keyStrategy = newValue
                essential.keyDecodingStrategy = switch newValue {
                case .useDefaultKeys: .useDefaultKeys
                case .convertFromSnakeCase: .convertFromSnakeCase
                case .custom(let function): .custom(function)
                }
                return replaced
            }
            withExtendedLifetime(replaced) {}
        }
    }

    @preconcurrency
    open var userInfo: [CodingUserInfoKey: any Sendable] {
        get { essential.userInfo }
        set { essential.userInfo = newValue }
    }

    @available(iOS 15.0, *)
    open var allowsJSON5: Bool {
        get { essential.allowsJSON5 }
        set { essential.allowsJSON5 = newValue }
    }

    @available(iOS 15.0, *)
    open var assumesTopLevelDictionary: Bool {
        get { essential.assumesTopLevelDictionary }
        set { essential.assumesTopLevelDictionary = newValue }
    }

    public init() {
    }

    open func decode<T>(_ type: T.Type, from data: Data) throws -> T where T: Decodable {
        try essential.decode(type, from: data)
    }

    @available(iOS 17.0, *)
    open func decode<T>(_ type: T.Type, from data: Data, configuration: T.DecodingConfiguration) throws -> T
    where T: DecodableWithConfiguration {
        try essential.decode(type, from: data, configuration: configuration)
    }

    @available(iOS 17.0, *)
    open func decode<T, C>(_ type: T.Type, from data: Data, configuration: C.Type) throws -> T
    where T: DecodableWithConfiguration, C: DecodingConfigurationProviding, T.DecodingConfiguration == C.DecodingConfiguration {
        try decode(type, from: data, configuration: C.decodingConfiguration)
    }

    /// `formatted(_:)` as swift-foundation's framework build reads it: the string, read as any
    /// string is, then the formatter as it is at the time of the decode; no date is
    /// `dataCorrupted` at the value's path.
    private static func parsed(by formatter: DateFormatter) -> FoundationEssentials.JSONDecoder.DateDecodingStrategy {
        .custom { decoder in
            let string = try decoder.singleValueContainer().decode(String.self)
            guard let date = formatter.date(from: string) else {
                throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath,
                    debugDescription: "Date string does not match format expected by formatter."))
            }
            return date
        }
    }
}

extension JSONDecoder: @unchecked Sendable {}
