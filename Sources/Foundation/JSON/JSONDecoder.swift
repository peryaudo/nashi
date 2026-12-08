// SPDX-License-Identifier: Apache-2.0
// The JSON decoder class and its four strategy enumerations, declared from
// https://developer.apple.com/documentation/foundation/jsondecoder and the pages of its members
// (docs/spec/Foundation/JSONDecoder.md, "What Nashi declares"). The class is declared in the
// module Foundation, over the class of the same name that the module exports from
// swift-foundation: outside Apple's framework build that class has no case `formatted(_:)`,
// whose payload is a class of this module.

import FoundationEssentials
internal import NashiRuntime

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

    open var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy {
        get { nashiUnimplemented("JSONDecoder.dateDecodingStrategy") }
        set { nashiUnimplemented("JSONDecoder.dateDecodingStrategy") }
    }

    open var dataDecodingStrategy: JSONDecoder.DataDecodingStrategy {
        get { nashiUnimplemented("JSONDecoder.dataDecodingStrategy") }
        set { nashiUnimplemented("JSONDecoder.dataDecodingStrategy") }
    }

    open var nonConformingFloatDecodingStrategy: JSONDecoder.NonConformingFloatDecodingStrategy {
        get { nashiUnimplemented("JSONDecoder.nonConformingFloatDecodingStrategy") }
        set { nashiUnimplemented("JSONDecoder.nonConformingFloatDecodingStrategy") }
    }

    open var keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy {
        get { nashiUnimplemented("JSONDecoder.keyDecodingStrategy") }
        set { nashiUnimplemented("JSONDecoder.keyDecodingStrategy") }
    }

    @preconcurrency
    open var userInfo: [CodingUserInfoKey: any Sendable] {
        get { nashiUnimplemented("JSONDecoder.userInfo") }
        set { nashiUnimplemented("JSONDecoder.userInfo") }
    }

    @available(iOS 15.0, *)
    open var allowsJSON5: Bool {
        get { nashiUnimplemented("JSONDecoder.allowsJSON5") }
        set { nashiUnimplemented("JSONDecoder.allowsJSON5") }
    }

    @available(iOS 15.0, *)
    open var assumesTopLevelDictionary: Bool {
        get { nashiUnimplemented("JSONDecoder.assumesTopLevelDictionary") }
        set { nashiUnimplemented("JSONDecoder.assumesTopLevelDictionary") }
    }

    public init() {
        nashiUnimplemented("JSONDecoder.init()")
    }

    open func decode<T>(_ type: T.Type, from data: Data) throws -> T where T: Decodable {
        nashiUnimplemented("JSONDecoder.decode(_:from:)")
    }

    @available(iOS 17.0, *)
    open func decode<T>(_ type: T.Type, from data: Data, configuration: T.DecodingConfiguration) throws -> T
    where T: DecodableWithConfiguration {
        nashiUnimplemented("JSONDecoder.decode(_:from:configuration:)")
    }

    @available(iOS 17.0, *)
    open func decode<T, C>(_ type: T.Type, from data: Data, configuration: C.Type) throws -> T
    where T: DecodableWithConfiguration, C: DecodingConfigurationProviding, T.DecodingConfiguration == C.DecodingConfiguration {
        nashiUnimplemented("JSONDecoder.decode(_:from:configuration:)")
    }
}

extension JSONDecoder: @unchecked Sendable {}
