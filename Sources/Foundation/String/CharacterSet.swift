// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
internal import Synchronization

public struct CharacterSet: Sendable {
    static let limit = 0x110000
    static let planeBytes = 8192
    private static let stringBitmapThreshold = 64
    private static let wordCount = limit / UInt64.bitWidth

    // CF builtin identifiers used by the keyed archive format (memo D24).
    enum Predefined: Int, Sendable {
        case controlCharacters = 1, whitespaces, whitespacesAndNewlines, decimalDigits, letters
        case lowercaseLetters, uppercaseLetters, nonBaseCharacters, decomposables, alphanumerics
        case punctuationCharacters, illegalCharacters, capitalizedLetters, symbols, newlines
        case urlUserAllowed, urlPasswordAllowed, urlHostAllowed, urlPathAllowed
        case urlQueryAllowed, urlFragmentAllowed

        var set: CharacterSet {
            switch self {
            case .controlCharacters: return .controlCharacters
            case .whitespaces: return .whitespaces
            case .whitespacesAndNewlines: return .whitespacesAndNewlines
            case .decimalDigits: return .decimalDigits
            case .letters: return .letters
            case .lowercaseLetters: return .lowercaseLetters
            case .uppercaseLetters: return .uppercaseLetters
            case .nonBaseCharacters: return .nonBaseCharacters
            case .decomposables: return .decomposables
            case .alphanumerics: return .alphanumerics
            case .punctuationCharacters: return .punctuationCharacters
            case .illegalCharacters: return .illegalCharacters
            case .capitalizedLetters: return .capitalizedLetters
            case .symbols: return .symbols
            case .newlines: return .newlines
            case .urlUserAllowed: return .urlUserAllowed
            case .urlPasswordAllowed: return .urlPasswordAllowed
            case .urlHostAllowed: return .urlHostAllowed
            case .urlPathAllowed: return .urlPathAllowed
            case .urlQueryAllowed: return .urlQueryAllowed
            case .urlFragmentAllowed: return .urlFragmentAllowed
            }
        }
    }

    enum Representation: Sendable {
        case empty, string([UInt16], usesBMPProjection: Bool), range(Range<Int>), predefined(Predefined), bitmap
    }

    var representation: Representation = .empty
    var isInverted = false
    var bridgesAsMutable = false
    private var usesMutableReferenceClass = false
    var archivesEmptyAsBitmap: Bool { usesMutableReferenceClass }
    private var storedPlanes: UInt32 = 0
    private var serializedDifferences: Set<Int> = []

    final class BridgeCache: Sendable {
        fileprivate let reference = Mutex<NSCharacterSet?>(nil)

        func forget(_ object: NSCharacterSet) {
            reference.withLock { reference in
                if reference === object { reference = nil }
            }
        }
    }

    private var bridgeCache = BridgeCache()

    func bridgedReference() -> NSCharacterSet {
        if bridgesAsMutable { return NSMutableCharacterSet(value: self) }
        return bridgeCache.reference.withLock { reference in
            if let reference { return reference }
            var snapshot = self
            snapshot.bridgeCache = BridgeCache()
            let object: NSCharacterSet
            if usesMutableReferenceClass {
                object = NSMutableCharacterSet(value: snapshot)
            } else {
                object = NSCharacterSet(value: snapshot)
            }
            object.bridgeOwner = bridgeCache
            reference = object
            return object
        }
    }

    // Sparse string sets stay small. Dense sets use a copy-on-write Unicode-domain bitmap.
    private enum Membership: Sendable {
        case points(Set<UInt32>)
        case bitmap([UInt64])
    }

    private var membership: Membership = .points([])

    private var words: [UInt64] {
        switch membership {
        case .bitmap(let words): return words
        case .points(let points):
            var words = [UInt64](repeating: 0, count: Self.wordCount)
            for point in points { Self.setBit(Int(point), in: &words) }
            return words
        }
    }

    public init() {}

    public init(charactersIn string: String) {
        self.init(units: string._bridgeToObjectiveC().units)
    }

    init(units: [UInt16], projectingMixedString: Bool = true) {
        usesMutableReferenceClass = true
        var points = Set<UInt32>()
        var index = 0
        while index < units.count {
            let member = scalar(in: units, at: index)
            points.insert(member.value)
            index += member.count
        }
        // String construction can keep a BMP projection independently of its supplementary
        // planes. See the mixed-string bitmap and range-removal observations in memo Q3.
        let hasBMP = points.contains { $0 <= 0xFFFF }
        let hasSupplementary = points.contains { $0 > 0xFFFF }
        // The string-storage sweeps in memo Q21 change representation at 64 UTF-16 units.
        let usesBitmap = units.count >= Self.stringBitmapThreshold
        let usesBMPProjection = !usesBitmap && projectingMixedString && hasBMP && hasSupplementary
        if usesBMPProjection {
            points = Self.bmpProjection(of: points)
        }
        membership = .points(points)
        if usesBitmap {
            membership = .bitmap(words)
            representation = .bitmap
        } else if !hasBMP, points.count == 1, let point = points.first {
            representation = .range(Int(point)..<(Int(point) + 1))
        } else {
            representation = .string(units, usesBMPProjection: usesBMPProjection)
        }
    }

    mutating func insertString(_ units: [UInt16]) {
        if !isInverted, case .empty = representation {
            let other = Self(units: units)
            if other.isEmpty {
                usesMutableReferenceClass = true
                bridgeCache = BridgeCache()
            } else {
                let preserveMutableBridge = bridgesAsMutable
                self = other
                bridgesAsMutable = preserveMutableBridge
            }
        } else {
            let other = Self(units: units, projectingMixedString: false)
            materializeSupplementaryPlanes(touchedBy: other)
            if isInverted, other.hasSupplementaryMembers {
                let excludesFirstRun = storedPlanes == 0 &&
                    words.dropFirst(Self.planeBytes / 8).allSatisfy { $0 == .max }
                combine(other, forcingBitmap: true, usingMutableReference: true, |)
                if excludesFirstRun { excludeFirstSupplementaryRun(in: units) }
            } else if !appendToBMPString(other, countsSupplementaryUTF16: true) {
                combine(other, usingMutableReference: true, |)
            }
        }
    }

    private mutating func excludeFirstSupplementaryRun(in units: [UInt16]) {
        var visitedPlanes: UInt32 = 0
        var excluded: Set<Int> = []
        func record(_ run: Range<Int>) {
            let firstPlane = run.lowerBound >> 16
            let lastPlane = (run.upperBound - 1) >> 16
            for plane in firstPlane...lastPlane {
                let base = plane << 16
                let segment = max(run.lowerBound, base)..<min(run.upperBound, base + 0x10000)
                let mask = UInt32(1) << plane
                if visitedPlanes & mask != 0 {
                    excluded.subtract(segment)
                    serializedDifferences.subtract(segment)
                } else if plane == firstPlane {
                    excluded.formUnion(segment)
                } else {
                    // A continuation plane carries the run's low bits in its bitmap (Q29).
                    serializedDifferences.formUnion(segment)
                    let firstOffset = run.lowerBound & 0xFFFF
                    serializedDifferences.formUnion((base + firstOffset)..<(base + 0x10000))
                }
                visitedPlanes |= mask
            }
        }

        var run: Range<Int>?
        var index = 0
        while index < units.count {
            let item = scalar(in: units, at: index)
            index += item.count
            guard item.value > 0xFFFF else { continue }
            let point = Int(item.value)
            if let current = run, current.upperBound == point {
                run = current.lowerBound..<(point + 1)
            } else {
                if let run { record(run) }
                run = point..<(point + 1)
            }
        }
        if let run { record(run) }
        if !serializedDifferences.isEmpty { storedPlanes |= visitedPlanes }

        var result = words
        for point in excluded {
            result[point >> 6] &= ~(UInt64(1) << (point & 63))
        }
        membership = .bitmap(result)
    }

    private var isStringBacked: Bool {
        if case .string = representation { return true }
        return false
    }

    private var hasOnlySupplementaryMembers: Bool {
        !hasSetBits(inPlane: 0) && hasSupplementaryMembers
    }

    private var hasSupplementaryMembers: Bool {
        (UInt8(1)...16).contains(where: hasSetBits(inPlane:))
    }

    mutating func unionMembership(_ other: Self) {
        if !other.isInverted { materializeSupplementaryPlanes(touchedBy: other) }
        if isInverted, !other.isInverted, other.hasOnlySupplementaryMembers {
            if case .range = other.representation, !isStringBacked {
                combine(other, forcingBitmap: true, usingMutableReference: true, |)
            } else {
                combine(other, forcingBitmap: true, usingMutableReference: true) { $0 & ~$1 }
            }
        } else if !appendToBMPString(other, countsSupplementaryUTF16: false) {
            combine(projectedStringOperand(other), usingMutableReference: true, |)
        }
    }

    mutating func symmetricDifferenceMembership(_ other: Self) {
        if isInverted, !other.isInverted, other.hasOnlySupplementaryMembers {
            combine(other, forcingBitmap: true) { $0 & ~$1 }
        } else {
            combine(other, ^)
        }
    }

    private mutating func appendToBMPString(_ other: Self, countsSupplementaryUTF16: Bool) -> Bool {
        guard !isInverted, !other.isInverted,
              case .string(_, let wasProjected) = representation,
              case .points(let existing) = membership,
              existing.allSatisfy({ $0 <= 0xFFFF }),
              case .points(let incoming) = other.membership else { return false }
        guard !incoming.isEmpty else { return true }

        // The append sweeps in memo Q24 distinguish string insertion from set union.
        let projection = Self.bmpProjection(of: incoming)
        let supplementary = incoming.filter { $0 > 0xFFFF }
        let incomingCount = countsSupplementaryUTF16 ? incoming.count + supplementary.count : projection.count
        if existing.count + incomingCount >= Self.stringBitmapThreshold {
            combine(other, usingMutableReference: true, |)
            return true
        }

        let appended = existing.union(projection)
        if appended != existing {
            membership = .points(appended)
            representation = .string(appended.sorted().map(UInt16.init),
                                     usesBMPProjection: wasProjected || !supplementary.isEmpty)
            bridgeCache = BridgeCache()
        }
        return true
    }

    private static func bmpProjection(of points: Set<UInt32>) -> Set<UInt32> {
        Set(points.map { $0 & 0xFFFF })
    }

    func projectedStringOperand(_ operand: Self) -> Self {
        guard !isInverted, !operand.isInverted,
              case .string(_, usesBMPProjection: true) = representation,
              case .points(let points) = operand.membership else { return operand }
        switch operand.representation {
        case .string, .range:
            var projected = operand
            projected.membership = .points(Self.bmpProjection(of: points))
            return projected
        default:
            return operand
        }
    }

    init(predefined: Predefined, ranges: [Int]) {
        var words = [UInt64](repeating: 0, count: Self.wordCount)
        for index in stride(from: 0, to: ranges.count, by: 2) {
            Self.setRange(ranges[index]..<(ranges[index + 1] + 1), in: &words)
        }
        membership = .bitmap(words)
        representation = .predefined(predefined)
    }

    init(points: Range<Int>) {
        guard !points.isEmpty else { return }
        var words = [UInt64](repeating: 0, count: Self.wordCount)
        Self.setRange(points, in: &words)
        membership = .bitmap(words)
        representation = .range(points)
    }

    init(range: NSRange) {
        if range.length == 0 {
            self.init()
        } else {
            precondition(range.location >= 0 && range.location < Self.limit &&
                         range.length > 0 && range.length <= Self.limit - range.location)
            self.init(points: range.location..<(range.location + range.length))
        }
    }

    private static func setBit(_ point: Int, in words: inout [UInt64]) {
        words[point >> 6] |= UInt64(1) << (point & 63)
    }

    private static func setRange(_ range: Range<Int>, in words: inout [UInt64]) {
        let last = range.upperBound - 1
        let firstWord = range.lowerBound >> 6
        let lastWord = last >> 6
        let firstMask = UInt64.max << (range.lowerBound & 63)
        let lastMask = UInt64.max >> (63 - (last & 63))
        if firstWord == lastWord {
            words[firstWord] |= firstMask & lastMask
        } else {
            words[firstWord] |= firstMask
            for word in (firstWord + 1)..<lastWord { words[word] = .max }
            words[lastWord] |= lastMask
        }
    }

    public func contains(_ member: Unicode.Scalar) -> Bool { holds(member.value) }

    func holds(_ scalar: UInt32) -> Bool {
        guard scalar < UInt32(Self.limit) else { return false }
        switch membership {
        case .points(let points): return points.contains(scalar)
        case .bitmap(let words): return words[Int(scalar) >> 6] & (UInt64(1) << (scalar & 63)) != 0
        }
    }

    public var inverted: CharacterSet {
        var result = self
        result.invert()
        return result
    }

    public mutating func invert() {
        membership = .bitmap(words.map { ~$0 })
        bridgeCache = BridgeCache()
        isInverted.toggle()
    }

    private var hasNoMembers: Bool {
        guard storedPlanes == 0 else { return false }
        switch membership {
        case .points(let points): return points.isEmpty
        case .bitmap(let words): return words.allSatisfy { $0 == 0 }
        }
    }

    public func hasMember(inPlane plane: UInt8) -> Bool {
        guard plane <= 16 else { return false }
        if plane == 0 {
            if storedPlanes != 0 { return true }
            if case .string = representation, case .points(let points) = membership,
               points.contains(where: { $0 > 0xFFFF }) { return true }
        }
        if storedPlanes & (UInt32(1) << plane) != 0 { return true }
        return hasSetBits(inPlane: plane)
    }

    private func hasSetBits(inPlane plane: UInt8) -> Bool {
        switch membership {
        case .points(let points): return points.contains { $0 >> 16 == UInt32(plane) }
        case .bitmap(let words):
            let start = Int(plane) * Self.planeBytes / 8
            return words[start..<(start + Self.planeBytes / 8)].contains { $0 != 0 }
        }
    }

    var urlComponent: URLComponent? {
        guard !isInverted, case .predefined(let set) = representation else { return nil }
        switch set {
        case .urlQueryAllowed: return .query
        case .urlPathAllowed: return .path
        case .urlUserAllowed: return .user
        case .urlPasswordAllowed: return .password
        case .urlHostAllowed: return .host
        case .urlFragmentAllowed: return .fragment
        default: return nil
        }
    }

    public init(bitmapRepresentation data: Data) {
        let bytes = Array(data)
        func load(_ start: Int, _ count: Int) -> [UInt64] {
            var planeWords = [UInt64](repeating: 0, count: Self.planeBytes / 8)
            for index in 0..<count {
                planeWords[index >> 3] |= UInt64(bytes[start + index]) << ((index & 7) * 8)
            }
            return planeWords
        }
        var words = [UInt64](repeating: 0, count: Self.wordCount)
        let width = Self.planeBytes
        words.replaceSubrange(0..<(width / 8), with: load(0, min(bytes.count, width)))
        var offset = width
        while offset + width < bytes.count {
            let plane = Int(bytes[offset])
            precondition(plane != 0)
            if plane <= 16 {
                storedPlanes |= UInt32(1) << plane
                let start = plane * width / 8
                words.replaceSubrange(start..<(start + width / 8), with: load(offset + 1, width))
            }
            offset += width + 1
        }
        membership = .bitmap(words)
        representation = .bitmap
    }

    private var serializedWords: [UInt64] {
        var result = words
        for point in serializedDifferences {
            result[point >> 6] ^= UInt64(1) << (point & 63)
        }
        return result
    }

    public var bitmapRepresentation: Data {
        var data = Data()
        let words = serializedWords
        let emitsAllPlanes: Bool
        if case .predefined(.illegalCharacters) = representation {
            // The serialized builtin includes empty planes (memo Q6).
            emitsAllPlanes = true
        } else {
            emitsAllPlanes = false
        }
        for plane in UInt8(0)...16 where plane == 0 || emitsAllPlanes ||
            hasMember(inPlane: plane) {
            if plane != 0 { data.append(plane) }
            let start = Int(plane) * Self.planeBytes / 8
            for word in words[start..<(start + Self.planeBytes / 8)] {
                var littleEndian = word.littleEndian
                withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
            }
        }
        return data
    }

    mutating func combine(
        _ other: Self, forcingBitmap: Bool = false, usingMutableReference: Bool = false,
        _ operation: (UInt64, UInt64) -> UInt64
    ) {
        let left = words
        let right = other.words
        let result = zip(left, right).map { operation($0, $1) }
        guard forcingBitmap || result != left else { return }
        membership = .bitmap(result)
        serializedDifferences = serializedDifferences.filter { point in
            let word = point >> 6
            let bit = UInt64(1) << (point & 63)
            return (left[word] ^ result[word]) & bit == 0
        }
        if usingMutableReference { usesMutableReferenceClass = true }
        bridgeCache = BridgeCache()
        representation = .bitmap
        isInverted = false
    }

    private mutating func materializeSupplementaryPlanes(touchedBy other: Self) {
        materializeSupplementaryPlanes { other.hasSetBits(inPlane: $0) }
    }

    private mutating func materializeSupplementaryPlanes(where matches: (UInt8) -> Bool) {
        let points = serializedDifferences.filter { matches(UInt8($0 >> 16)) }
        guard !points.isEmpty else { return }
        var result = words
        for point in points {
            result[point >> 6] ^= UInt64(1) << (point & 63)
        }
        membership = .bitmap(result)
        serializedDifferences.subtract(points)
        bridgeCache = BridgeCache()
    }

    private static func planeMask(from lower: Int, through upper: Int) -> [UInt64] {
        var mask = [UInt64](repeating: 0, count: planeBytes / 8)
        if lower <= upper {
            setRange(lower..<(upper + 1), in: &mask)
        } else if lower >> 3 != upper >> 3 {
            setRange(lower..<((lower | 7) + 1), in: &mask)
            setRange((upper & ~7)..<(upper + 1), in: &mask)
        }
        return mask
    }

    private mutating func intersectSupplementaryBlocks(with operand: Self, complement: Bool) -> Bool {
        guard !serializedDifferences.isEmpty else { return false }
        let planeWidth = Self.planeBytes / 8
        let operandWords = operand.words
        let bmpWord: UInt64 = complement ? .max : 0
        let bitmapOperand: Bool
        if case .bitmap = operand.representation { bitmapOperand = true } else { bitmapOperand = false }
        let bmpStartingRange: Range<Int>?
        if case .range(let range) = operand.representation, range.lowerBound <= 0xFFFF {
            bmpStartingRange = range
        } else {
            bmpStartingRange = nil
        }
        guard bitmapOperand || bmpStartingRange != nil ||
              operandWords.prefix(planeWidth).allSatisfy({ $0 == bmpWord }),
              operandWords.dropFirst(planeWidth).contains(where: { $0 != bmpWord }) else { return false }

        var result = serializedWords
        for word in 0..<planeWidth {
            result[word] &= complement ? operandWords[word] : ~operandWords[word]
        }
        for plane in UInt8(1)...16 {
            if hasMember(inPlane: plane) { storedPlanes |= UInt32(1) << plane }
            let start = Int(plane) * planeWidth
            let block = start..<(start + planeWidth)
            if let range = bmpStartingRange, Int(plane) <= (range.upperBound - 1) >> 16 {
                let upper = min(0xFFFF, range.upperBound - 1 - (Int(plane) << 16))
                let mask = Self.planeMask(from: range.lowerBound, through: upper)
                for (word, bits) in zip(block, mask) { result[word] &= bits }
            } else {
                let hasOperandBlock = operandWords[block].contains { $0 != bmpWord }
                for word in block {
                    let operandBits = complement ? ~operandWords[word] : operandWords[word]
                    // Range and string operands intersect the serialized blocks directly (Q31).
                    result[word] &= bitmapOperand ? (hasOperandBlock ? ~operandBits : 0) : operandBits
                }
            }
        }
        membership = .bitmap(result)
        serializedDifferences.removeAll()
        isInverted = false
        representation = .bitmap
        bridgeCache = BridgeCache()
        return true
    }

    mutating func subtractMembership(_ other: Self) {
        if !other.isInverted, !other.isEmpty,
           intersectSupplementaryBlocks(with: other, complement: false) { return }
        combine(other) { $0 & ~$1 }
    }

    private mutating func restoreWrappedLeadingSingleton(removing tail: Int) {
        let head = tail & ~0xFFFF
        guard tail == head + 0xFFFF,
              serializedDifferences.contains(tail), serializedDifferences.contains(head),
              serializedDifferences.lazy.filter({ $0 >> 16 == tail >> 16 }).count == 2 else { return }
        // Removing the trailing singleton of a wrapped pair restores the leading bit (Q30).
        serializedDifferences.remove(head)
        bridgeCache = BridgeCache()
    }

    private mutating func removeCrossPlaneRun(_ range: Range<Int>) -> Bool {
        let firstPlane = range.lowerBound >> 16
        let lastPlane = (range.upperBound - 1) >> 16
        guard !serializedDifferences.isEmpty, firstPlane != lastPlane else { return false }

        var result = words
        var bitmap = serializedWords
        let divergentPlanes = Set(serializedDifferences.map { $0 >> 16 })
        let width = Self.planeBytes / 8
        for plane in firstPlane...lastPlane {
            let base = plane << 16
            let lower = max(range.lowerBound - base, 0)
            let upper = min(range.upperBound - 1 - base, 0xFFFF)
            let block = (plane * width)..<((plane + 1) * width)
            let stored = storedPlanes & (UInt32(1) << plane) != 0
            let startsInDivergentPlane = plane == firstPlane && divergentPlanes.contains(plane)
            let memberMask = Self.planeMask(from: lower, through: upper)
            let usesWrappedOffsets = plane > firstPlane && (firstPlane == 0 || !stored)
            let bitmapMask = usesWrappedOffsets
                ? Self.planeMask(from: range.lowerBound & 0xFFFF, through: upper)
                : memberMask

            serializedDifferences = serializedDifferences.filter { $0 >> 16 != plane }
            for (index, word) in block.enumerated() {
                if startsInDivergentPlane { bitmap[word] = result[word] }
                if firstPlane == 0 && divergentPlanes.contains(plane) {
                    result[word] = bitmap[word] & ~memberMask[index]
                } else if lower == 0 && upper == 0xFFFF {
                    result[word] &= ~bitmapMask[index]
                    storedPlanes |= UInt32(1) << plane
                } else if plane == 0 || startsInDivergentPlane {
                    result[word] &= ~memberMask[index]
                }
                bitmap[word] &= ~bitmapMask[index]
                var differingBits = bitmap[word] ^ result[word]
                while differingBits != 0 {
                    serializedDifferences.insert(word * 64 + differingBits.trailingZeroBitCount)
                    differingBits &= differingBits - 1
                }
            }
        }
        membership = .bitmap(result)
        bridgeCache = BridgeCache()
        return true
    }

    mutating func removeString(_ other: Self) {
        if !serializedDifferences.isEmpty, case .points(let points) = other.membership,
           let first = points.min(), let last = points.max() {
            if Int(last - first + 1) == points.count,
               removeCrossPlaneRun(Int(first)..<(Int(last) + 1)) { return }
            let byPlane = Dictionary(grouping: points) { $0 >> 16 }
            for plane in byPlane.values where plane.count == 1 {
                if let point = plane.first { restoreWrappedLeadingSingleton(removing: Int(point)) }
            }
        }
        materializeSupplementaryPlanes(touchedBy: other)
        combine(other) { $0 & ~$1 }
    }

    mutating func intersect(_ other: Self) {
        if other.isInverted,
           intersectSupplementaryBlocks(with: other, complement: true) { return }
        let previousPlanes = storedPlanes
        for plane in UInt8(1)...16 where storedPlanes & (UInt32(1) << plane) != 0 {
            if !other.hasMember(inPlane: plane) {
                storedPlanes &= ~(UInt32(1) << plane)
            }
        }
        if storedPlanes != previousPlanes { bridgeCache = BridgeCache() }
        combine(other, &)
    }

    mutating func removeRange(_ other: Self) {
        guard !other.isEmpty else { return }
        if !isInverted, case .string = representation,
           case .range(let range) = other.representation, range.upperBound > 0x10000 {
            // Supplementary range mutation promotes string storage and retains its blocks.
            for plane in UInt8(1)...16 where hasMember(inPlane: plane) {
                storedPlanes |= UInt32(1) << plane
            }
            representation = .bitmap
            bridgeCache = BridgeCache()
        }
        if case .range(let range) = other.representation {
            if removeCrossPlaneRun(range) { return }
            if range.count == 1 { restoreWrappedLeadingSingleton(removing: range.lowerBound) }
        }
        materializeSupplementaryPlanes(touchedBy: other)
        combine(other) { $0 & ~$1 }
    }

    @discardableResult
    public mutating func insert(_ character: Unicode.Scalar) -> (inserted: Bool, memberAfterInsert: Unicode.Scalar) {
        materializeSupplementaryPlanes { $0 == UInt8(character.value >> 16) }
        if !contains(character) {
            mutatePoint(character.value, inserting: true)
            representation = .bitmap
            isInverted = false
        }
        // The scalar insertion reports success even for an existing member (memo Q9).
        return (true, character)
    }

    @discardableResult
    public mutating func remove(_ character: Unicode.Scalar) -> Unicode.Scalar? {
        let wasMember = contains(character)
        let point = Int(character.value)
        restoreWrappedLeadingSingleton(removing: point)
        materializeSupplementaryPlanes { $0 == UInt8(character.value >> 16) }
        guard wasMember else { return nil }
        mutatePoint(character.value, inserting: false)
        representation = .bitmap
        isInverted = false
        return character
    }

    private mutating func mutatePoint(_ scalar: UInt32, inserting: Bool) {
        serializedDifferences.remove(Int(scalar))
        bridgeCache = BridgeCache()
        switch membership {
        case .points(var points):
            if inserting { points.insert(scalar) } else { points.remove(scalar) }
            membership = .points(points)
        case .bitmap(var words):
            let point = Int(scalar)
            if inserting {
                Self.setBit(point, in: &words)
            } else {
                words[point >> 6] &= ~(UInt64(1) << (point & 63))
            }
            membership = .bitmap(words)
        }
    }

    public func isSuperset(of other: CharacterSet) -> Bool {
        if case .points(let points) = other.membership { return points.allSatisfy(holds) }
        return zip(words, other.words).allSatisfy { $0 & $1 == $1 }
    }

    public static func == (lhs: CharacterSet, rhs: CharacterSet) -> Bool {
        if case .empty = lhs.representation, !lhs.isInverted { return rhs.hasNoMembers }
        if case .empty = rhs.representation, !rhs.isInverted { return lhs.hasNoMembers }
        if case .points(let left) = lhs.membership, case .points(let right) = rhs.membership {
            return left == right
        }
        guard lhs.serializedWords == rhs.serializedWords else { return false }
        let differingPlanes = lhs.storedPlanes ^ rhs.storedPlanes
        // An explicit zero block affects equality, while occupied planes already agree.
        for plane in UInt8(1)...16 where differingPlanes & (UInt32(1) << plane) != 0 {
            if !lhs.hasSetBits(inPlane: plane) { return false }
        }
        return true
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(words.prefix(Self.planeBytes / 8))
    }
}
