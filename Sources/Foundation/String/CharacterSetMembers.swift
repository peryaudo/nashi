// SPDX-License-Identifier: Apache-2.0

import ObjectiveC
import FoundationEssentials

extension CharacterSet: SetAlgebra, Hashable {
    public init(charactersIn range: Range<Unicode.Scalar>) {
        self.init(points: Int(range.lowerBound.value)..<Int(range.upperBound.value))
    }

    public init(charactersIn range: ClosedRange<Unicode.Scalar>) {
        self.init(points: Int(range.lowerBound.value)..<(Int(range.upperBound.value) + 1))
    }

    public init?(contentsOfFile file: String) {
        guard let data = try? Data(_contentsOfFile: file, options: []) else { return nil }
        self.init(bitmapRepresentation: data)
    }

    public mutating func insert(charactersIn range: Range<Unicode.Scalar>) {
        formUnion(CharacterSet(charactersIn: range))
    }

    public mutating func insert(charactersIn range: ClosedRange<Unicode.Scalar>) {
        formUnion(CharacterSet(charactersIn: range))
    }

    public mutating func insert(charactersIn string: String) {
        insertString(string._bridgeToObjectiveC().units)
    }

    public mutating func remove(charactersIn range: Range<Unicode.Scalar>) {
        removeRange(CharacterSet(charactersIn: range))
    }

    public mutating func remove(charactersIn range: ClosedRange<Unicode.Scalar>) {
        removeRange(CharacterSet(charactersIn: range))
    }

    public mutating func remove(charactersIn string: String) {
        let units = string._bridgeToObjectiveC().units
        removeString(CharacterSet(units: units, projectingMixedString: false))
    }

    @discardableResult
    public mutating func update(with character: Unicode.Scalar) -> Unicode.Scalar? {
        insert(character).memberAfterInsert
    }

    public func union(_ other: Self) -> Self {
        var result = self
        result.formUnion(other)
        return result
    }

    public mutating func formUnion(_ other: Self) { unionMembership(other) }

    public func intersection(_ other: Self) -> Self {
        var result = self
        result.formIntersection(other)
        return result
    }

    public mutating func formIntersection(_ other: Self) { intersect(other) }

    public func subtracting(_ other: Self) -> Self {
        var result = self
        result.subtract(other)
        return result
    }

    public mutating func subtract(_ other: Self) { subtractMembership(other) }

    public func symmetricDifference(_ other: Self) -> Self {
        var result = self
        result.formSymmetricDifference(other)
        return result
    }

    public mutating func formSymmetricDifference(_ other: Self) { symmetricDifferenceMembership(other) }
}

extension CharacterSet: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        let contents: String
        switch representation {
        case .empty: contents = isInverted ? "All" : "Empty"
        case .string(let units, let usesBMPProjection):
            if units.isEmpty {
                contents = isInverted ? "All" : "Empty"
                break
            }
            let describedUnits: [UInt16]
            if usesBMPProjection {
                var projected: [UInt16] = []
                var index = 0
                while index < units.count {
                    let item = scalar(in: units, at: index)
                    projected.append(UInt16(truncatingIfNeeded: item.value))
                    index += item.count
                }
                describedUnits = projected
            } else {
                describedUnits = units
            }
            let items = Set(describedUnits).sorted().map { unit in
                let hex = String(unit, radix: 16, uppercase: true)
                return "U+" + String(repeating: "0", count: 4 - hex.count) + hex
            }
            contents = "Items(" + items.joined(separator: " ") + ")"
        case .range(let range):
            contents = "Range(" + String(range.lowerBound) + ", " + String(range.count) + ")"
        case .predefined(let set):
            contents = set.rawValue > Predefined.newlines.rawValue ? "Bitmap" : "Predefined \(set.title) Set"
        case .bitmap: contents = "Bitmap"
        }
        return "<CFCharacterSet \(contents)>"
    }

    public var debugDescription: String { description }
}

private extension CharacterSet.Predefined {
    var title: String {
        switch self {
        case .controlCharacters: return "Control"
        case .whitespaces: return "Whitespace"
        case .whitespacesAndNewlines: return "WhitespaceAndNewline"
        case .decimalDigits: return "DecimalDigit"
        case .letters: return "Letter"
        case .lowercaseLetters: return "LowercaseLetter"
        case .uppercaseLetters: return "UppercaseLetter"
        case .nonBaseCharacters: return "NonBase"
        case .decomposables: return "Decomposable"
        case .alphanumerics: return "AlphaNumeric"
        case .punctuationCharacters: return "Punctuation"
        case .illegalCharacters: return "Illegal"
        case .capitalizedLetters: return "TitlecaseLetter"
        case .symbols: return "Symbol"
        case .newlines: return "Newline"
        default: return ""
        }
    }
}

extension CharacterSet: Codable {
    private enum CodingKeys: Int, CodingKey { case bitmap }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(bitmapRepresentation: try container.decode(Data.self, forKey: .bitmap))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(bitmapRepresentation, forKey: .bitmap)
    }
}

extension CharacterSet: ReferenceConvertible {
    public typealias ReferenceType = NSCharacterSet

    public func _bridgeToObjectiveC() -> NSCharacterSet {
        bridgedReference()
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSCharacterSet, result: inout CharacterSet?) {
        var snapshot = input.value
        snapshot.bridgesAsMutable = input is NSMutableCharacterSet
        result = snapshot
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSCharacterSet, result: inout CharacterSet?) -> Bool {
        _forceBridgeFromObjectiveC(input, result: &result)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSCharacterSet?) -> CharacterSet {
        guard let source else { return CharacterSet() }
        var result: CharacterSet?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}
