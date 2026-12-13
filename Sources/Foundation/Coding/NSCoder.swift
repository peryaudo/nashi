// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md C1-C3, D8-D13, F4-F7, S7-S9.

import FoundationEssentials

public let NSKeyedArchiveRootObjectKey = "root"

extension NSExceptionName {
    public static let invalidArgumentException = NSExceptionName(rawValue: "NSInvalidArgumentException")
    public static let rangeException = NSExceptionName(rawValue: "NSRangeException")
    public static let invalidArchiveOperationException = NSExceptionName(rawValue: "NSInvalidArchiveOperationException")
    public static let invalidUnarchiveOperationException = NSExceptionName(rawValue: "NSInvalidUnarchiveOperationException")
}

internal func codingError(_ code: Int = NSCoderReadCorruptError) -> NSError {
    NSError(domain: NSCocoaErrorDomain, code: code, userInfo: [NSDebugDescriptionErrorKey: "Invalid keyed archive or value"])
}

extension NSCoder {
    public typealias DecodingFailurePolicy = __NSDecodingFailurePolicy

    @objc open dynamic var decodingFailurePolicy: DecodingFailurePolicy {
        returningErrors ? .setErrorAndReturn : .raiseException
    }

    @objc open dynamic func failWithError(_ error: any Error) {
        guard decodingFailurePolicy == .setErrorAndReturn else {
            fatalError("NSCoder decoding failure: \(error)")
        }
        recordedFailure = error
    }

    public func decodeBytes(forKey key: String, minimumLength length: Int) -> UnsafePointer<UInt8>? {
        var count = 0
        guard let bytes = decodeBytes(forKey: key, returnedLength: &count) else { return nil }
        guard count >= length else {
            failWithError(codingError())
            return nil
        }
        return bytes
    }

    public func decodeBytes(withMinimumLength length: Int) -> UnsafeMutableRawPointer? {
        var count = 0
        guard let bytes = decodeBytes(withReturnedLength: &count) else { return nil }
        guard count >= length else {
            failWithError(codingError())
            return nil
        }
        return bytes
    }

    // A top-level call reports its failure to the caller and restores the enclosing decode.
    internal func topLevel<T>(_ read: () -> T) throws -> T {
        let previous = recordedFailure
        let policy = returningErrors
        returningErrors = true
        defer {
            returningErrors = policy
            recordedFailure = previous
        }
        let value = read()
        if let error { throw error }
        return value
    }

    @available(iOS, introduced: 9.0, deprecated: 27.3)
    @nonobjc public func decodeTopLevelObject() throws -> Any? {
        try topLevel { decodeObject() }
    }

    @available(iOS, introduced: 9.0, deprecated: 27.3)
    @nonobjc public func decodeTopLevelObject(forKey key: String) throws -> Any? {
        try topLevel { decodeObject(forKey: key) }
    }

    public func decodeTopLevelObject<T: NSObject & NSCoding>(of cls: T.Type, forKey key: String) throws -> T? {
        try topLevel { decodeObject(of: cls, forKey: key) }
    }

    @nonobjc public func decodeTopLevelObject(of classes: [AnyClass]?, forKey key: String) throws -> Any? {
        try topLevel { decodeObject(of: classes, forKey: key) }
    }

    public func decodePropertyList(forKey key: String) -> Any? {
        decodeObject(of: [NSString.self, NSNumber.self, NSData.self, NSDate.self, NSArray.self, NSDictionary.self], forKey: key)
    }

    @nonobjc public func decodeArrayOfObjects<T: NSObject & NSSecureCoding>(ofClass cls: T.Type, forKey key: String) -> [T]? {
        decodeArrayOfObjects(ofClasses: [cls], forKey: key) as? [T]
    }

    @nonobjc public func decodeArrayOfObjects(ofClasses classes: [AnyClass], forKey key: String) -> [Any]? {
        guard let array = decodeObject(of: [NSArray.self] + classes, forKey: key) as? NSArray else { return nil }
        var result: [Any] = []
        for element in array {
            if element is NSArray || element is NSDictionary {
                failWithError(codingError())
                return nil
            }
            result.append(element)
        }
        return result
    }

    @nonobjc public func decodeDictionary<K: NSObject & NSCopying & NSSecureCoding, V: NSObject & NSSecureCoding>(
        withKeyClass keyClass: K.Type, objectClass: V.Type, forKey key: String
    ) -> [K: V]? {
        decodeDictionary(withKeysOfClasses: [keyClass], objectsOfClasses: [objectClass], forKey: key) as? [K: V]
    }

    @nonobjc public func decodeDictionary(
        withKeysOfClasses keyClasses: [AnyClass], objectsOfClasses classes: [AnyClass], forKey key: String
    ) -> [AnyHashable: Any]? {
        decodeObject(of: [NSDictionary.self] + keyClasses + classes, forKey: key) as? [AnyHashable: Any]
    }
}
