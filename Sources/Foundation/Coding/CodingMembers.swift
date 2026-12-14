// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md K5, O1-O2, R1-R2, R6-R7, R11.
// Class clusters keep their designated initializers in Objective-C.

import FoundationEssentials

extension NSString {
    // docs/spec/Foundation/NSCoding.md K5, Y15.
    @objc open class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) open func encode(with coder: NSCoder) {
        // Y10 and Y10a. Only the keyed archiver stores a string inline.
        if let archive = coder as? NSKeyedArchiver {
            archive.encodeInlineString(NSString(characters: units, length: units.count), forKey: "NS.string")
        } else {
            let bytes = Array((self as String).utf8)
            coder.encodeBytes(bytes, length: bytes.count, forKey: "NS.bytes")
        }
    }
}

@_cdecl("_NashiDecodeString")
internal func decodeString(_ coder: NSCoder) -> NSString? {
    if let archive = coder as? NSKeyedUnarchiver {
        return archive.decodeInlineString(forKey: "NS.string")
    }
    var length = 0
    guard let bytes = coder.decodeBytes(forKey: "NS.bytes", returnedLength: &length),
          length >= 0, coder.error == nil else { return nil }
    return NSString(bytes: bytes, length: length, encoding: String.Encoding.utf8.rawValue)
}

extension NSError {
    // docs/spec/Foundation/NSCoding.md K5, Y15.
    @objc open class var supportsSecureCoding: Bool { true }

    public func encode(with coder: NSCoder) {
        coder.encode(code, forKey: "NSCode")
        coder.encode(domain, forKey: "NSDomain")
        let info = userInfo
        coder.encode(info.isEmpty ? nil : info, forKey: "NSUserInfo")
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
        if !coder.allowsKeyedCoding {
            // Y18, D6. Snapshot before the coder can mutate the source.
            var size = Int32(count)
            let members = (0..<Int(size)).map { object(at: $0) }
            coder.encodeValue(ofObjCType: "i", at: &size)
            for member in members { coder.encode(member) }
            return
        }
        encodeMembers(with: coder)
    }

    internal func encodeMembers(with coder: NSCoder) {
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
    if coder.allowsKeyedCoding { return decodeKeyedMembers(coder) }
    // D6, Y18. Read the count before requesting any of the sequential objects.
    var size: Int32 = 0
    coder.decodeValue(ofObjCType: "i", at: &size, size: MemoryLayout<Int32>.size)
    guard coder.error == nil, size >= 0 else { return nil }
    var objects: [Any] = []
    for _ in 0..<size {
        guard let member = coder.decodeObject(), coder.error == nil else { return nil }
        objects.append(member)
    }
    return NSArray(array: objects)
}

@_cdecl("_NashiDecodeKeyedMembers")
internal func decodeKeyedMembers(_ coder: NSCoder) -> NSArray? {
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
        if let archive = coder as? NSKeyedArchiver, let keys = archive.orderedKeys(for: self) {
            let values = keys.map { key in
                guard let value = object(forKey: key) else { fatalError("Missing dictionary entry") }
                return value
            }
            archive.encodeReferences(keys, forKey: "NS.keys")
            archive.encodeReferences(values, forKey: "NS.objects")
            return
        }
        // Y15, Y17. Keep a subclass's enumerator alive while taking the snapshot.
        let iterator = keyEnumerator()
        var entries: [(key: Any, value: Any)] = []
        while let key = iterator.nextObject() {
            guard let value = object(forKey: key) else { fatalError("Missing dictionary entry") }
            entries.append((key, value))
        }
        if let archive = coder as? NSKeyedArchiver {
            archive.encodeReferences(entries.map { $0.key }, forKey: "NS.keys")
            archive.encodeReferences(entries.map { $0.value }, forKey: "NS.objects")
            return
        }
        for (index, entry) in entries.enumerated() {
            coder.encode(entry.key, forKey: "NS.key.\(index)")
            coder.encode(entry.value, forKey: "NS.object.\(index)")
        }
    }
}

@_cdecl("_NashiDecodeDictionary")
internal func decodeDictionary(_ coder: NSCoder) -> NSDictionary? {
    if let archive = coder as? NSKeyedUnarchiver {
        guard let keys = archive.decodeReferences(forKey: "NS.keys") as? [any NSCopying],
              let values = archive.decodeReferences(forKey: "NS.objects") else {
            if coder.error == nil { coder.failWithError(codingError()) }
            return nil
        }
        guard keys.count == values.count else {
            let reason = "counts dont match between objects (\(values.count)) and keys (\(keys.count))"
            coder.failWithError(codingError(localized: reason))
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

extension NSKeyedArchiver: KeyedCodingAttributeEncoder {
    package func encodedAttributes(_ attributes: [String: Any]) -> Any {
        let dictionary = NSMutableDictionary(capacity: attributes.count)
        for (key, value) in attributes {
            let object: AnyObject
            switch value {
            case let value as Calendar: object = NSCalendar(value)
            case let value as Locale: object = NSLocale(localeIdentifier: value.identifier)
            case let value as TimeZone: object = NSTimeZone.archiveObject(for: value)
            case let value as Date: object = NSDate(timeIntervalSinceReferenceDate: value.timeIntervalSinceReferenceDate)
            default: object = value as AnyObject
            }
            dictionary.setObject(object, forKey: key as NSString)
        }
        return dictionary
    }
}

extension NSKeyedUnarchiver: KeyedCodingAttributeDecoder {
    package func decodedAttributes(_ object: Any?) -> [String: Any]? {
        guard let dictionary = object as? [String: Any] else { return nil }
        return dictionary.mapValues { value in
            switch value {
            case let calendar as NSCalendar: return calendar.value
            case let locale as NSLocale: return locale.locale
            case let zone as NSTimeZone: return zone.value
            default: return value
            }
        }
    }
}
