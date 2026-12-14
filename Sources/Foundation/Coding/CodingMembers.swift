// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md K5, O1-O2, R1-R2, R6-R7, R11.
// Class clusters keep their designated initializers in Objective-C.

import FoundationEssentials

extension NSString {
    // docs/spec/Foundation/NSCoding.md K5.
    public class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        if let archive = coder as? NSKeyedArchiver {
            archive.encodeInlineString(NSString(characters: units, length: units.count), forKey: "NS.string")
            return
        }
        units.withUnsafeBytes { bytes in
            coder.encodeBytes(bytes.bindMemory(to: UInt8.self).baseAddress, length: bytes.count, forKey: "NS.string")
        }
    }
}

@_cdecl("_NashiDecodeString")
internal func decodeString(_ coder: NSCoder) -> NSString? {
    guard coder.containsValue(forKey: "NS.string") else { return nil }
    if let archive = coder as? NSKeyedUnarchiver,
       let string = archive.decodeInlineString(forKey: "NS.string") { return string }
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

// D2, D9. NSKeyedUnarchiver keeps the enclosing allowed classes active as it
// resolves references. Give another secure coder that same list explicitly.
internal func decodeMember(_ coder: NSCoder, forKey key: String) -> Any? {
    if coder.requiresSecureCoding && !(coder is NSKeyedUnarchiver) {
        let allowed: [AnyClass]? = coder.allowedClasses?.compactMap { $0.base as? AnyClass }
        return coder.decodeObject(of: allowed, forKey: key)
    }
    return coder.decodeObject(forKey: key)
}

extension NSArray {
    // docs/spec/Foundation/NSCoding.md K5.
    public class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        if let archive = coder as? NSKeyedArchiver {
            archive.encodeReferences((0..<count).map { object(at: $0) }, forKey: "NS.objects")
            return
        }
        // NSCoding.md Y10a: other keyed coders see indexed calls.
        for index in 0..<count {
            coder.encode(object(at: index), forKey: "NS.object.\(index)")
        }
    }
}

@_cdecl("_NashiDecodeArray")
internal func decodeArray(_ coder: NSCoder) -> NSArray? {
    if let archive = coder as? NSKeyedUnarchiver {
        guard let members = archive.decodeReferences(forKey: "NS.objects") else { return nil }
        return NSArray(array: members)
    }
    var objects: [Any] = []
    while coder.containsValue(forKey: "NS.object.\(objects.count)") {
        guard let item = decodeMember(coder, forKey: "NS.object.\(objects.count)") else { return nil }
        objects.append(item)
    }
    guard coder.error == nil else { return nil }
    return NSArray(array: objects)
}

extension NSDictionary {
    // docs/spec/Foundation/NSCoding.md K5.
    public class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        if let archive = coder as? NSKeyedArchiver {
            let entries = Array(self)
            archive.encodeReferences(entries.map { $0.key }, forKey: "NS.keys")
            archive.encodeReferences(entries.map { $0.value }, forKey: "NS.objects")
            return
        }
        for (index, entry) in enumerated() {
            coder.encode(entry.key, forKey: "NS.key.\(index)")
            coder.encode(entry.value, forKey: "NS.object.\(index)")
        }
    }
}

@_cdecl("_NashiDecodeDictionary")
internal func decodeDictionary(_ coder: NSCoder) -> NSDictionary? {
    if let archive = coder as? NSKeyedUnarchiver {
        guard let keys = archive.decodeReferences(forKey: "NS.keys") as? [any NSCopying],
              let values = archive.decodeReferences(forKey: "NS.objects"),
              keys.count == values.count else {
            if coder.error == nil { coder.failWithError(codingError()) }
            return nil
        }
        return NSDictionary(objects: values, forKeys: keys)
    }
    var keys: [any NSCopying] = []
    var values: [Any] = []
    while coder.containsValue(forKey: "NS.key.\(keys.count)") {
        guard let key = decodeMember(coder, forKey: "NS.key.\(keys.count)") as? NSCopying,
              let value = decodeMember(coder, forKey: "NS.object.\(keys.count)") else { return nil }
        keys.append(key)
        values.append(value)
    }
    guard coder.error == nil else { return nil }
    return NSDictionary(objects: values, forKeys: keys)
}
