// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2000-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The binary form of property lists, version "00": eight bytes of header, the objects, the table of
// their offsets and a trailer of 32 bytes. Adapted from swiftlang/swift-corelibs-foundation at the tag
// swift-6.4.3-RELEASE: the references of keyed archives, `_appendInt`, `_appendUID`, `_appendString`,
// `_appendNumber`, `_appendObject`, `_flattenPlist`, `_byteCount`, `__CFBinaryPlistWriteOrPresize`,
// `_getSizedInt`, `__CFBinaryPlistGetTopLevelInfo`, `_readInt`, `_getOffsetOfRefAt`,
// `__CFBinaryPlistCreateObjectFiltered` and `__CFTryParseBinaryPlist` of
// `Sources/CoreFoundation/CFBinaryPList.c`, and of `CFNumberCreate` of
// `Sources/CoreFoundation/CFNumber.c` the numbers that are not finite. Changed by Nashi: written in Swift over an array of bytes;
// the objects iOS holds in a pointer are found by their values (PointerHeldValue); only a string is
// accepted as the key of a dictionary, as the oracle answered
// (conformance/goldens/Foundation/PropertyList/q4_integer_key.json); there are no key paths; and a
// container that contains itself is left to the limit of the nesting, which it always reaches.

import FoundationEssentials

/// The reference to an object that a keyed archive holds: equal to itself only.
internal final class KeyedArchiverUID: NSObject {
    let value: UInt32

    init(_ value: UInt32) {
        self.value = value
        super.init()
    }

    // NSCoding.md Y16 and NSAttributedString.md W1–W9 observe the reference payload.
    // URLRequest.md U46 observes the addresses in both descriptions.
    override var description: String {
        let address = UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque())
        let typeAddress = UInt(bitPattern: ObjectIdentifier(KeyedArchiverUID.self))
        return "<CFKeyedArchiverUID 0x\(String(address, radix: 16)) [0x\(String(typeAddress, radix: 16))]>{value = \(value)}"
    }

    override var debugDescription: String { description }
}

/// The high four bits of the byte an object begins with.
private enum Marker {
    static let simple: UInt8 = 0x00
    static let integer: UInt8 = 0x10
    static let real: UInt8 = 0x20
    static let date: UInt8 = 0x30
    static let data: UInt8 = 0x40
    static let ascii: UInt8 = 0x50
    static let utf16: UInt8 = 0x60
    static let uid: UInt8 = 0x80
    static let array: UInt8 = 0xA0
    static let set: UInt8 = 0xC0
    static let dictionary: UInt8 = 0xD0
    /// Whole bytes.
    static let null: UInt8 = 0x00
    static let no: UInt8 = 0x08
    static let yes: UInt8 = 0x09
}

private let headerLength = 8
private let trailerLength = 32

// MARK: - Writing

internal struct BinaryPropertyListWriter {
    /// What one object is for the references to it: its address, or the value where iOS holds that
    /// instead of an address or has one object for it.
    private enum Identity: Hashable {
        case address(ObjectIdentifier)
        case pointer(PointerHeldValue)
        case boolean(Bool)
        case floatConstant(UInt32)
        case doubleConstant(UInt64)

        // CFNumberCreate shares positive zero and one per floating type, and
        // uses double constants for infinities and NaN (PropertyList.md N18).
        static func constant(_ number: NSNumber) -> Identity? {
            guard type(of: number) == NSNumber.self else { return nil }
            switch number.contents {
            case .float(let value) where value.bitPattern == 0 || value == 1:
                return .floatConstant(value.bitPattern)
            case .double(let value) where value.bitPattern == 0 || value == 1 || !value.isFinite:
                return .doubleConstant(value.isNaN ? Double.nan.bitPattern : value.bitPattern)
            default:
                return nil
            }
        }
    }

    private struct Entry {
        let object: PropertyListKind
        /// The elements, or all keys and then all values.
        var content: [Identity] = []
    }

    private var entries: [Entry] = []
    /// Holds what `entries` names by address.
    private var held: [AnyObject] = []
    private var numbers: [Identity: Int] = [:]
    private var bytes: [UInt8] = Array("bplist00".utf8)

    /// Nil when an object in it is of none of the kinds of a property list.
    static func data(of object: AnyObject) -> Data? {
        var writer = BinaryPropertyListWriter()
        guard writer.flatten(object) != nil else {
            return nil
        }
        return writer.write()
    }

    /// Numbers the object and what it contains, the object first. A leaf met before is not numbered
    /// again; a boolean and a container are written again, though every reference is to the first.
    private mutating func flatten(_ object: AnyObject) -> Identity? {
        let kind = PropertyListKind(object)
        let identity: Identity
        if case .boolean(let value) = kind {
            identity = .boolean(value)
        } else if case .number(let number) = kind, let constant = Identity.constant(number) {
            identity = constant
        } else {
            identity = PointerHeldValue(object).map(Identity.pointer) ?? .address(ObjectIdentifier(object))
        }
        let content: [AnyObject]
        switch kind {
        case .string, .number, .date, .data:
            if numbers[identity] != nil {
                return identity
            }
            content = []
        case .boolean, .uid:
            content = []
        case .array(let array):
            content = objects(of: array)
        case .dictionary(let dictionary):
            let pairs = Foundation.entries(of: dictionary)
            content = pairs.map(\.key) + pairs.map(\.value)
        case .other:
            return nil
        }
        let number = entries.count
        entries.append(Entry(object: kind))
        held.append(object)
        if numbers[identity] == nil {
            numbers[identity] = number
        }
        var identities: [Identity] = []
        for element in content {
            guard let identity = flatten(element) else {
                return nil
            }
            identities.append(identity)
        }
        entries[number].content = identities
        return identity
    }

    private mutating func write() -> Data {
        let referenceSize = BinaryPropertyListWriter.size(of: entries.count)
        var offsets: [Int] = []
        for entry in entries {
            offsets.append(bytes.count)
            append(entry, referenceSize: referenceSize)
        }
        let table = bytes.count
        let offsetSize = BinaryPropertyListWriter.size(of: table)
        for offset in offsets {
            append(UInt64(offset), size: offsetSize)
        }
        bytes.append(contentsOf: [0, 0, 0, 0, 0, 0, UInt8(offsetSize), UInt8(referenceSize)])
        for word in [entries.count, 0, table] {
            append(UInt64(word), size: 8)
        }
        return Data(bytes)
    }

    /// The least of 1, 2, 4 and 8 bytes that hold the count.
    private static func size(of count: Int) -> Int {
        [1, 2, 4].first { count >> (8 * $0) == 0 } ?? 8
    }

    private mutating func append(_ value: UInt64, size: Int) {
        for index in (0..<size).reversed() {
            bytes.append(UInt8(truncatingIfNeeded: value >> (8 * UInt64(index))))
        }
    }

    private mutating func append(integer value: UInt64) {
        let power = value <= 0xFF ? 0 : value <= 0xFFFF ? 1 : value <= 0xFFFF_FFFF ? 2 : 3
        bytes.append(Marker.integer | UInt8(power))
        append(value, size: 1 << power)
    }

    private mutating func append(marker: UInt8, count: Int) {
        bytes.append(marker | UInt8(min(count, 15)))
        if count >= 15 {
            append(integer: UInt64(count))
        }
    }

    private mutating func append(_ number: NSNumber) {
        switch number.contents {
        case .float(let value):
            bytes.append(Marker.real | 2)
            append(UInt64(value.bitPattern), size: 4)
        case .double(let value):
            bytes.append(Marker.real | 3)
            append(value.isNaN ? Double.nan.bitPattern : value.bitPattern, size: 8)
        case .integer(let value):
            append(integer: UInt64(bitPattern: value))
        case .unsigned(let value):
            // Eight bytes are a signed number.
            if value > UInt64(Int64.max) {
                bytes.append(Marker.integer | 4)
                append(0, size: 8)
                append(value, size: 8)
            } else {
                append(integer: value)
            }
        }
    }

    private mutating func append(_ entry: Entry, referenceSize: Int) {
        switch entry.object {
        case .string(let string):
            let units = string.units
            if units.allSatisfy({ $0 < 0x80 }) {
                append(marker: Marker.ascii, count: units.count)
                bytes.append(contentsOf: units.map { UInt8($0) })
            } else {
                append(marker: Marker.utf16, count: units.count)
                for unit in units {
                    append(UInt64(unit), size: 2)
                }
            }
        case .number(let number):
            append(number)
        case .boolean(let value):
            bytes.append(value ? Marker.yes : Marker.no)
        case .data(let data):
            append(marker: Marker.data, count: data.length)
            bytes.append(contentsOf: UnsafeRawBufferPointer(start: data.bytes, count: data.length))
        case .date(let date):
            bytes.append(Marker.date | 3)
            append(date.timeIntervalSinceReferenceDate.bitPattern, size: 8)
        case .uid(let uid):
            let size = BinaryPropertyListWriter.size(of: Int(uid.value))
            bytes.append(Marker.uid | UInt8(size - 1))
            append(UInt64(uid.value), size: size)
        case .array:
            append(marker: Marker.array, count: entry.content.count)
        case .dictionary:
            append(marker: Marker.dictionary, count: entry.content.count / 2)
        case .other:
            return
        }
        for identity in entry.content {
            append(UInt64(numbers[identity]!), size: referenceSize)
        }
    }
}

// MARK: - Reading

/// A new dictionary of the entries with the keys themselves, of which the first of equal ones stays
/// (NSDictionary.m).
@_silgen_name("_NashiNewDictionaryRetainingKeys")
private func newDictionary(
    _ keys: UnsafePointer<AnyObject>?, _ values: UnsafePointer<AnyObject>?, _ count: Int, _ isMutable: Bool
) -> NSDictionary

internal struct BinaryPropertyListReader {
    private let bytes: [UInt8]
    private let mutability: UInt
    private let offsetSize: Int
    private let referenceSize: Int
    private let count: Int
    /// Where the objects end and the table of their offsets begins.
    private let table: Int
    /// The immutable objects read, by their offsets.
    private var read: [Int: AnyObject] = [:]

    static func read(_ bytes: [UInt8], mutability: UInt) -> AnyObject? {
        guard var reader = BinaryPropertyListReader(bytes, mutability: mutability) else {
            return nil
        }
        let top = reader.sizedInteger(at: bytes.count - 16, size: 8)
        return reader.object(number: top).flatMap { reader.object(at: $0, depth: 0) }
    }

    /// Nil unless the header and the trailer are there and every number of the trailer fits the rest.
    private init?(_ bytes: [UInt8], mutability: UInt) {
        guard bytes.count > headerLength + trailerLength, bytes.starts(with: "bplist0".utf8) else {
            return nil
        }
        self.bytes = bytes
        self.mutability = mutability
        let trailer = bytes.count - trailerLength
        offsetSize = Int(bytes[trailer + 6])
        referenceSize = Int(bytes[trailer + 7])
        let words = [8, 16, 24].map { word in
            bytes[(trailer + word)..<(trailer + word + 8)].reduce(UInt64(0)) { $0 << 8 | UInt64($1) }
        }
        guard let count = Int(exactly: words[0]), let table = Int(exactly: words[2]),
              count >= 1, words[1] < words[0], table > headerLength, table < trailer,
              offsetSize >= 1, referenceSize >= 1 else {
            return nil
        }
        self.count = count
        self.table = table
        let (size, isTooLarge) = count.multipliedReportingOverflow(by: offsetSize)
        guard !isTooLarge, size == trailer - table,
              referenceSize >= 8 || words[0] < 1 << (8 * UInt64(referenceSize)),
              offsetSize >= 8 || words[2] < 1 << (8 * UInt64(offsetSize)) else {
            return nil
        }
        for number in 0..<count where sizedInteger(at: table + number * offsetSize, size: offsetSize) >= words[2] {
            return nil
        }
    }

    /// The last eight of the bytes as a number.
    private func sizedInteger(at position: Int, size: Int) -> UInt64 {
        bytes[position..<position + size].reduce(0) { $0 << 8 | UInt64($1) }
    }

    /// The offset of an object by its number, or nil where the table has none.
    private func object(number: UInt64) -> Int? {
        guard number < UInt64(count) else {
            return nil
        }
        return Int(sizedInteger(at: table + Int(number) * offsetSize, size: offsetSize))
    }

    /// The count of an object, which is in its marker or the integer after it, and where what it
    /// counts, each of `size` bytes, begins; nil when that goes beyond the objects.
    private func counted(at offset: Int, size: Int) -> (count: Int, start: Int)? {
        var start = offset + 1
        var count = Int(bytes[offset] & 0x0F)
        if count == 15 {
            guard start < table, bytes[start] & 0xF0 == Marker.integer else {
                return nil
            }
            let length = 1 << Int(bytes[start] & 0x0F)
            guard start + length < table else {
                return nil
            }
            // The size of the integer is kept in one byte, where 256 and more are 0.
            let value = sizedInteger(at: start + 1, size: Int(UInt8(truncatingIfNeeded: length)))
            guard let exact = Int(exactly: value) else {
                return nil
            }
            count = exact
            start += 1 + length
        }
        let (length, isTooLarge) = count.multipliedReportingOverflow(by: size)
        guard !isTooLarge, length <= table - start else {
            return nil
        }
        return (count, start)
    }

    private var hasMutableLeaves: Bool {
        mutability == PropertyListOption.mutableContainersAndLeaves
    }

    private mutating func object(at offset: Int, depth: Int) -> AnyObject? {
        guard depth <= propertyListMaximumDepth else {
            return nil
        }
        if let object = read[offset] {
            return object
        }
        guard offset >= headerLength else {
            return nil
        }
        let marker = bytes[offset]
        let object: AnyObject?
        var isShared = true
        switch marker & 0xF0 {
        case Marker.simple:
            switch marker {
            case Marker.null: return NSNull()
            case Marker.no: return NSNumber(value: false)
            case Marker.yes: return NSNumber(value: true)
            default: return nil
            }
        case Marker.integer:
            object = integer(at: offset)
        case Marker.real:
            object = real(at: offset)
        case Marker.date:
            guard marker == Marker.date | 3, offset + 8 < table else {
                return nil
            }
            object = NSDate(timeIntervalSinceReferenceDate: Double(bitPattern: sizedInteger(at: offset + 1, size: 8)))
        case Marker.data:
            object = data(at: offset)
            isShared = !hasMutableLeaves
        case Marker.ascii, Marker.utf16:
            object = string(at: offset)
            isShared = !hasMutableLeaves
        case Marker.uid:
            let size = Int(marker & 0x0F) + 1
            guard offset + size < table, let value = UInt32(exactly: sizedInteger(at: offset + 1, size: size)) else {
                return nil
            }
            object = KeyedArchiverUID(value)
        case Marker.array, Marker.set:
            object = collection(at: offset, depth: depth)
            isShared = mutability == 0
        case Marker.dictionary:
            object = dictionary(at: offset, depth: depth)
            isShared = mutability == 0
        default:
            return nil
        }
        if isShared, let object {
            read[offset] = object
        }
        return object
    }

    // MARK: Leaves

    /// Up to four bytes are without a sign, eight have one, and of sixteen the last eight count,
    /// without one.
    private func integer(at offset: Int) -> AnyObject? {
        let size = 1 << Int(bytes[offset] & 0x0F)
        guard size <= 16, offset + size < table else {
            return nil
        }
        let value = sizedInteger(at: offset + 1, size: size)
        return size == 16 ? NSNumber(value: value) : NSNumber(value: Int64(bitPattern: value))
    }

    private func real(at offset: Int) -> AnyObject? {
        switch bytes[offset] & 0x0F {
        case 2 where offset + 4 < table:
            let value = Float(bitPattern: UInt32(sizedInteger(at: offset + 1, size: 4)))
            return value.isFinite ? NSNumber(value: value) : number(notFinite: Double(value))
        case 3 where offset + 8 < table:
            let value = Double(bitPattern: sizedInteger(at: offset + 1, size: 8))
            return value.isFinite ? NSNumber(value: value) : number(notFinite: value)
        default:
            return nil
        }
    }

    /// There is one number that is not a number, and one of each infinity, all of 64 bits.
    private func number(notFinite value: Double) -> NSNumber {
        NSNumber(value: value.isNaN ? .nan : value)
    }

    private func data(at offset: Int) -> AnyObject? {
        guard let (count, start) = counted(at: offset, size: 1) else {
            return nil
        }
        let content = Array(bytes[start..<start + count])
        return hasMutableLeaves ? NSMutableData(bytes: content, length: count) : NSData(bytes: content, length: count)
    }

    /// A byte of 0x80 and more in an ASCII string is the character of its value.
    private func string(at offset: Int) -> AnyObject? {
        let size = bytes[offset] & 0xF0 == Marker.ascii ? 1 : 2
        guard let (count, start) = counted(at: offset, size: size) else {
            return nil
        }
        let units = (0..<count).map { UInt16(sizedInteger(at: start + $0 * size, size: size)) }
        return hasMutableLeaves ? makeMutableString(units) : NSString(characters: units, length: count)
    }

    // MARK: Containers

    private mutating func objects(from start: Int, count: Int, depth: Int) -> [AnyObject]? {
        var found: [AnyObject] = []
        for index in 0..<count {
            let reference = sizedInteger(at: start + index * referenceSize, size: referenceSize)
            guard let place = object(number: reference), let element = object(at: place, depth: depth + 1) else {
                return nil
            }
            found.append(element)
        }
        return found
    }

    private mutating func collection(at offset: Int, depth: Int) -> AnyObject? {
        guard let (count, start) = counted(at: offset, size: referenceSize),
              let found = objects(from: start, count: count, depth: depth) else {
            return nil
        }
        return found.withUnsafeBufferPointer { elements in
            if bytes[offset] & 0xF0 == Marker.array {
                return mutability == 0 ? NSArray(objects: elements.baseAddress, count: count)
                    : NSMutableArray(objects: elements.baseAddress, count: count)
            }
            return mutability == 0 ? NSSet(objects: elements.baseAddress, count: count)
                : NSMutableSet(objects: elements.baseAddress, count: count)
        }
    }

    private mutating func dictionary(at offset: Int, depth: Int) -> AnyObject? {
        guard let (count, start) = counted(at: offset, size: 2 * referenceSize),
              let keys = objects(from: start, count: count, depth: depth),
              keys.allSatisfy({ $0 is NSString }),
              let values = objects(from: start + count * referenceSize, count: count, depth: depth) else {
            return nil
        }
        return keys.withUnsafeBufferPointer { keys in
            values.withUnsafeBufferPointer { values in
                newDictionary(keys.baseAddress, values.baseAddress, count, mutability != 0)
            }
        }
    }
}
