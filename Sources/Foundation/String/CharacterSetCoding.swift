// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials

// Archive keys follow Apple's swift-corelibs-foundation and the CharacterSet memo D24.
extension NSCharacterSet {
    func encodeValue(with coder: NSCoder) {
        var writesInversion = true
        switch value.representation {
        case .predefined(let set) where set.rawValue <= CharacterSet.Predefined.newlines.rawValue:
            coder.encode(set.rawValue, forKey: "NSBuiltinID")
        case .range(let range):
            let packed = (Int64(range.lowerBound) << 32) | Int64(range.count)
            coder.encode(packed, forKey: "NSRange")
        case .string(let units, _):
            let text = units.withUnsafeBufferPointer {
                guard let start = $0.baseAddress, !$0.isEmpty else { return NSString(string: "") }
                return NSString(characters: start, length: $0.count)
            }
            encodeText(text, with: coder)
        case .empty where !value.archivesEmptyAsBitmap:
            encodeText(NSString(string: ""), with: coder)
        default:
            let bitmap = value.bitmapRepresentation
            if coder is NSKeyedArchiver {
                bitmap.withUnsafeBytes {
                    coder.encodeBytes($0.bindMemory(to: UInt8.self).baseAddress, length: $0.count, forKey: "NSBitmap")
                }
            } else {
                coder.encode(NSData(data: bitmap), forKey: "NSBitmapObject")
            }
            writesInversion = false
        }
        if writesInversion && value.isInverted { coder.encode(true, forKey: "NSIsInverted") }
    }

    private func encodeText(_ text: NSString, with coder: NSCoder) {
        if let archiver = coder as? NSKeyedArchiver {
            archiver.encodeInlineString(text, forKey: "NSString")
        } else {
            coder.encode(text, forKey: "NSStringObject")
        }
    }

    private static func decodeBuiltin(from coder: NSCoder, key: String) -> CharacterSet? {
        let identifier = coder.decodeInteger(forKey: key)
        guard identifier <= CharacterSet.Predefined.newlines.rawValue else { return nil }
        return CharacterSet.Predefined(rawValue: identifier)?.set
    }

    static func decodedValue(from coder: NSCoder) -> CharacterSet {
        var result: CharacterSet?
        if coder.containsValue(forKey: "NSBuiltinID") {
            result = decodeBuiltin(from: coder, key: "NSBuiltinID")
        } else if coder.containsValue(forKey: "NSRange") {
            let packed = UInt64(bitPattern: coder.decodeInt64(forKey: "NSRange"))
            let location = Int(packed >> 32)
            let length = Int(UInt32(truncatingIfNeeded: packed))
            if location <= CharacterSet.limit && length <= CharacterSet.limit - location {
                result = CharacterSet(points: location..<(location + length))
            }
        } else if coder.containsValue(forKey: "NSString") {
            if let text = (coder as? NSKeyedUnarchiver)?.decodeInlineString(forKey: "NSString") {
                result = CharacterSet(units: text.units)
            }
        } else if coder.containsValue(forKey: "NSStringObject") {
            if let text = coder.decodeObject(of: NSString.self, forKey: "NSStringObject") {
                result = CharacterSet(units: text.units)
            }
        } else if coder.containsValue(forKey: "NSBuiltinID2") {
            result = decodeBuiltin(from: coder, key: "NSBuiltinID2")
            if coder.containsValue(forKey: "NSIsInverted2"), coder.decodeBool(forKey: "NSIsInverted2") {
                result?.invert()
            }
        } else if coder.containsValue(forKey: "NSBitmap") {
            var length = 0
            if let bytes = coder.decodeBytes(forKey: "NSBitmap", returnedLength: &length) {
                result = CharacterSet(bitmapRepresentation: Data(bytes: bytes, count: length))
            }
        } else if coder.containsValue(forKey: "NSBitmapObject") {
            if let bitmap = coder.decodeObject(of: NSData.self, forKey: "NSBitmapObject") {
                result = CharacterSet(bitmapRepresentation: bitmap as Data)
            }
        }
        guard var value = result else {
            coder.failWithError(codingError(NSCoderReadCorruptError))
            return CharacterSet()
        }
        if coder.containsValue(forKey: "NSIsInverted"), coder.decodeBool(forKey: "NSIsInverted") {
            value.invert()
        }
        return value
    }
}
