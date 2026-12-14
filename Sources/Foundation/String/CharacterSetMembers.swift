// SPDX-License-Identifier: Apache-2.0
// The members of CharacterSet that CharacterSet.swift does not declare, and its conformances,
// from https://developer.apple.com/documentation/foundation/characterset and the pages of its
// members (docs/spec/Foundation/CharacterSet.md). The witnesses without a page of their own
// (hash(into:), the descriptions, Codable, the bridge) have the shape the memo cites from
// Apple's Darwin overlay [Ov].

import ObjectiveC
import FoundationEssentials

extension CharacterSet {
    public static var capitalizedLetters: CharacterSet { nashiUnimplemented("CharacterSet.capitalizedLetters") }

    public static var controlCharacters: CharacterSet { nashiUnimplemented("CharacterSet.controlCharacters") }

    public static var decomposables: CharacterSet { nashiUnimplemented("CharacterSet.decomposables") }

    public static var illegalCharacters: CharacterSet { nashiUnimplemented("CharacterSet.illegalCharacters") }

    public static var lowercaseLetters: CharacterSet { nashiUnimplemented("CharacterSet.lowercaseLetters") }

    public static var nonBaseCharacters: CharacterSet { nashiUnimplemented("CharacterSet.nonBaseCharacters") }

    public static var symbols: CharacterSet { nashiUnimplemented("CharacterSet.symbols") }

    public static var uppercaseLetters: CharacterSet { nashiUnimplemented("CharacterSet.uppercaseLetters") }

    public init(charactersIn range: Range<Unicode.Scalar>) {
        nashiUnimplemented("CharacterSet.init(charactersIn:)")
    }

    public init(charactersIn range: ClosedRange<Unicode.Scalar>) {
        nashiUnimplemented("CharacterSet.init(charactersIn:)")
    }

    public init(bitmapRepresentation data: Data) {
        nashiUnimplemented("CharacterSet.init(bitmapRepresentation:)")
    }

    public init?(contentsOfFile file: String) {
        nashiUnimplemented("CharacterSet.init(contentsOfFile:)")
    }

    public var bitmapRepresentation: Data { nashiUnimplemented("CharacterSet.bitmapRepresentation") }

    public mutating func invert() {
        nashiUnimplemented("CharacterSet.invert()")
    }

    public func hasMember(inPlane plane: UInt8) -> Bool {
        nashiUnimplemented("CharacterSet.hasMember(inPlane:)")
    }

    public mutating func insert(charactersIn range: Range<Unicode.Scalar>) {
        nashiUnimplemented("CharacterSet.insert(charactersIn:)")
    }

    public mutating func insert(charactersIn range: ClosedRange<Unicode.Scalar>) {
        nashiUnimplemented("CharacterSet.insert(charactersIn:)")
    }

    public mutating func insert(charactersIn string: String) {
        nashiUnimplemented("CharacterSet.insert(charactersIn:)")
    }

    public mutating func remove(charactersIn range: Range<Unicode.Scalar>) {
        nashiUnimplemented("CharacterSet.remove(charactersIn:)")
    }

    public mutating func remove(charactersIn range: ClosedRange<Unicode.Scalar>) {
        nashiUnimplemented("CharacterSet.remove(charactersIn:)")
    }

    public mutating func remove(charactersIn string: String) {
        nashiUnimplemented("CharacterSet.remove(charactersIn:)")
    }

    @discardableResult
    public mutating func insert(_ character: Unicode.Scalar) -> (inserted: Bool, memberAfterInsert: Unicode.Scalar) {
        nashiUnimplemented("CharacterSet.insert(_:)")
    }

    @discardableResult
    public mutating func update(with character: Unicode.Scalar) -> Unicode.Scalar? {
        nashiUnimplemented("CharacterSet.update(with:)")
    }

    @discardableResult
    public mutating func remove(_ character: Unicode.Scalar) -> Unicode.Scalar? {
        nashiUnimplemented("CharacterSet.remove(_:)")
    }

    public func union(_ other: CharacterSet) -> CharacterSet {
        nashiUnimplemented("CharacterSet.union(_:)")
    }

    public mutating func formUnion(_ other: CharacterSet) {
        nashiUnimplemented("CharacterSet.formUnion(_:)")
    }

    public func intersection(_ other: CharacterSet) -> CharacterSet {
        nashiUnimplemented("CharacterSet.intersection(_:)")
    }

    public mutating func formIntersection(_ other: CharacterSet) {
        nashiUnimplemented("CharacterSet.formIntersection(_:)")
    }

    public func subtracting(_ other: CharacterSet) -> CharacterSet {
        nashiUnimplemented("CharacterSet.subtracting(_:)")
    }

    public mutating func subtract(_ other: CharacterSet) {
        nashiUnimplemented("CharacterSet.subtract(_:)")
    }

    public func symmetricDifference(_ other: CharacterSet) -> CharacterSet {
        nashiUnimplemented("CharacterSet.symmetricDifference(_:)")
    }

    public mutating func formSymmetricDifference(_ other: CharacterSet) {
        nashiUnimplemented("CharacterSet.formSymmetricDifference(_:)")
    }

    public func isSuperset(of other: CharacterSet) -> Bool {
        nashiUnimplemented("CharacterSet.isSuperset(of:)")
    }
}

extension CharacterSet: Equatable {
    public static func == (lhs: CharacterSet, rhs: CharacterSet) -> Bool {
        nashiUnimplemented("CharacterSet.==(_:_:)")
    }
}

extension CharacterSet: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CharacterSet.hash(into:)")
    }
}

extension CharacterSet: SetAlgebra {}

extension CharacterSet: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String { nashiUnimplemented("CharacterSet.description") }

    public var debugDescription: String { nashiUnimplemented("CharacterSet.debugDescription") }
}

extension CharacterSet: Codable {
    public init(from decoder: Decoder) throws {
        nashiUnimplemented("CharacterSet.init(from:)")
    }

    public func encode(to encoder: Encoder) throws {
        nashiUnimplemented("CharacterSet.encode(to:)")
    }
}

extension CharacterSet: ReferenceConvertible {
    public typealias ReferenceType = NSCharacterSet

    public func _bridgeToObjectiveC() -> NSCharacterSet {
        nashiUnimplemented("CharacterSet._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSCharacterSet, result: inout CharacterSet?) {
        nashiUnimplemented("CharacterSet._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSCharacterSet, result: inout CharacterSet?) -> Bool {
        nashiUnimplemented("CharacterSet._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSCharacterSet?) -> CharacterSet {
        nashiUnimplemented("CharacterSet._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
