// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md K5, O1-O2, R1-R2, R6-R7, R11.
// Class clusters keep their designated initializers in Objective-C.

import FoundationEssentials

extension NSString {
    // docs/spec/Foundation/NSCoding.md K5.
    public class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        units.withUnsafeBytes { bytes in
            coder.encodeBytes(bytes.bindMemory(to: UInt8.self).baseAddress, length: bytes.count, forKey: "NS.string")
        }
    }
}

@_cdecl("_NashiDecodeString")
internal func decodeString(_ coder: NSCoder) -> NSString? {
    guard coder.containsValue(forKey: "NS.string") else { return nil }
    var length = 0
    let bytes = coder.decodeBytes(forKey: "NS.string", returnedLength: &length)
    guard length.isMultiple(of: 2), coder.error == nil else { return nil }
    let buffer = UnsafeRawBufferPointer(start: bytes, count: length)
    let units = stride(from: 0, to: length, by: 2).map { buffer.loadUnaligned(fromByteOffset: $0, as: UInt16.self) }
    return NSString(characters: units, length: units.count)
}

extension NSError {
    // docs/spec/Foundation/NSCoding.md K5.
    public class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        coder.encode(domain, forKey: "NSDomain")
        coder.encode(code, forKey: "NSCode")
        coder.encode(userInfo, forKey: "NSUserInfo")
    }
}

@_cdecl("_NashiDecodeError")
internal func decodeError(_ coder: NSCoder) -> NSError? {
    guard let domain = coder.decodeObject(of: NSString.self, forKey: "NSDomain") else { return nil }
    let code = coder.decodeInteger(forKey: "NSCode")
    let classes: [AnyClass] = [NSDictionary.self, NSArray.self, NSString.self, NSNumber.self, NSData.self, NSDate.self, NSError.self]
    let info = coder.decodeObject(of: classes, forKey: "NSUserInfo") as? [String: Any]
    return NSError(domain: domain as String, code: code, userInfo: info)
}

extension NSArray {
    // docs/spec/Foundation/NSCoding.md K5.
    public class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        for index in 0..<count {
            coder.encode(object(at: index), forKey: "NS.object.\(index)")
        }
    }
}

@_cdecl("_NashiDecodeArray")
internal func decodeArray(_ coder: NSCoder) -> NSArray? {
    var objects: [Any] = []
    while coder.containsValue(forKey: "NS.object.\(objects.count)") {
        guard let item = coder.decodeObject(forKey: "NS.object.\(objects.count)") else { return nil }
        objects.append(item)
    }
    return NSArray(array: objects)
}

extension NSDictionary {
    // docs/spec/Foundation/NSCoding.md K5.
    public class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        for (index, entry) in enumerated() {
            coder.encode(entry.key, forKey: "NS.key.\(index)")
            coder.encode(entry.value, forKey: "NS.object.\(index)")
        }
    }
}

@_cdecl("_NashiDecodeDictionary")
internal func decodeDictionary(_ coder: NSCoder) -> NSDictionary? {
    var keys: [any NSCopying] = []
    var values: [Any] = []
    while coder.containsValue(forKey: "NS.key.\(keys.count)") {
        guard let key = coder.decodeObject(forKey: "NS.key.\(keys.count)") as? NSCopying,
              let value = coder.decodeObject(forKey: "NS.object.\(keys.count)") else { return nil }
        keys.append(key)
        values.append(value)
    }
    return NSDictionary(objects: values, forKeys: keys)
}
