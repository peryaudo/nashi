// SPDX-License-Identifier: Apache-2.0
// PropertyListSerialization (https://developer.apple.com/documentation/foundation/propertylistserialization),
// from the pages of its members and the answers of the oracle (docs/spec/Foundation/PropertyList.md).
// The three formats are read and written in ThirdParty/swift-corelibs-foundation/Sources/Foundation
// (CFPropertyList.swift, CFPropertyListXML.swift, CFOldStylePList.swift, CFBinaryPList.swift).

import FoundationEssentials

@objc(NSPropertyListSerialization)
open class PropertyListSerialization: NSObject {
    public typealias PropertyListFormat = __NSPropertyListFormat
    public typealias ReadOptions = PropertyListSerialization.MutabilityOptions
    public typealias WriteOptions = Int

    @frozen
    public struct MutabilityOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static var mutableContainers: PropertyListSerialization.MutabilityOptions { MutabilityOptions(rawValue: 1) }

        public static var mutableContainersAndLeaves: PropertyListSerialization.MutabilityOptions { MutabilityOptions(rawValue: 2) }
    }

    /// Any format but XML reads the members of the list as the binary one does: only OpenStep, which
    /// has no numbers and dates, is checked for them.
    open class func propertyList(_ plist: Any, isValidFor format: PropertyListSerialization.PropertyListFormat) -> Bool {
        (try? PropertyListValidator.validate(plist as AnyObject, format: format.rawValue)) != nil
    }

    /// The options have no meaning. A format that cannot be written is an error without a description.
    open class func data(
        fromPropertyList plist: Any, format: PropertyListSerialization.PropertyListFormat, options opt: PropertyListSerialization.WriteOptions
    ) throws -> Data {
        let plist = plist as AnyObject
        guard isWritable(format) else {
            throw _GenericObjCError.nilError
        }
        do {
            try PropertyListValidator.validate(plist, format: format.rawValue)
        } catch let error as InvalidPropertyList {
            throw CocoaError(.propertyListWriteStream, userInfo: [
                NSDebugDescriptionErrorKey: "Property list invalid for format: \(format.rawValue) (\(error.reason))"])
        }
        guard let data = written(plist, format) else {
            throw _GenericObjCError.nilError
        }
        return data
    }

    /// The format is stored only when the data is read.
    open class func propertyList(
        from data: Data, options opt: PropertyListSerialization.ReadOptions = [],
        format: UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?
    ) throws -> Any {
        do {
            let (object, read) = try readPropertyList(data, options: opt.rawValue)
            format?.pointee = PropertyListFormat(rawValue: read)!
            return object
        } catch {
            throw CocoaError(.init(rawValue: error.code), userInfo: error.userInfo)
        }
    }

    // S1–S8. Validate before sending any bytes. A stream may accept only part of a write.
    open class func writePropertyList(
        _ plist: Any, to stream: OutputStream, format: PropertyListFormat, options opt: WriteOptions, error outError: NSErrorPointer
    ) -> Int {
        precondition(format != .openStep, "OpenStep property lists cannot be written to a stream")
        guard stream.streamStatus == .open else { return 0 }
        do {
            let bytes = try data(fromPropertyList: plist, format: format, options: opt)
            return try bytes.withUnsafeBytes { raw in
                let buffer = raw.bindMemory(to: UInt8.self)
                var offset = 0
                while offset < buffer.count {
                    let remaining = buffer.count - offset
                    let count = stream.write(buffer.baseAddress! + offset, maxLength: remaining)
                    guard count > 0, count <= remaining else {
                        // S17. The binary writer passes through the stream's error.
                        if format == .binary, let cause = stream.streamError { throw cause }
                        throw streamError(stream, .propertyListWriteStream,
                            "Property list writing could not be completed because the stream had an unknown error.")
                    }
                    offset += count
                }
                return offset
            }
        } catch {
            outError?.pointee = error as NSError
            return 0
        }
    }

    // A8, S9–S15. Read from the current position through EOF, leaving the stream with the caller.
    open class func propertyList(
        with stream: InputStream, options opt: ReadOptions = [], format: UnsafeMutablePointer<PropertyListFormat>?
    ) throws -> Any {
        var bytes = Data()
        var buffer = [UInt8](repeating: 0, count: 8192)
        while true {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count >= 0, count <= buffer.count else {
                throw streamError(stream, .propertyListReadStream,
                    "Property list reading could not be completed because the stream had an unknown error. Did you forget to open the stream?")
            }
            if count == 0 { break }
            bytes.append(contentsOf: buffer.prefix(count))
        }
        guard bytes.count >= 6 else {
            throw CocoaError(.propertyListReadCorrupt, userInfo: [NSDebugDescriptionErrorKey: "stream had too few bytes"])
        }
        return try propertyList(from: bytes, options: opt, format: format)
    }

    private static func streamError(_ stream: Stream, _ code: CocoaError.Code, _ text: String) -> CocoaError {
        var info: [String: Any] = [NSDebugDescriptionErrorKey: text]
        if let cause = stream.streamError { info[NSUnderlyingErrorKey] = cause as NSError }
        return CocoaError(code, userInfo: info)
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0, message: "Use data(fromPropertyList:format:options:)")
    open class func dataFromPropertyList(
        _ plist: Any, format: PropertyListSerialization.PropertyListFormat, errorDescription errorString: UnsafeMutablePointer<NSString?>?
    ) -> Data? {
        errorString?.pointee = nil
        guard isWritable(format) else {
            errorString?.pointee = format == .openStep
                ? "Property list format kCFPropertyListOpenStepFormat not supported for writing" : "Unknown format option"
            return nil
        }
        do {
            return try data(fromPropertyList: plist, format: format, options: 0)
        } catch {
            errorString?.pointee = description(of: error)
            return nil
        }
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0, message: "Use propertyList(from:options:format:)")
    open class func propertyListFromData(
        _ data: Data, mutabilityOption opt: PropertyListSerialization.MutabilityOptions = [],
        format: UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?, errorDescription errorString: UnsafeMutablePointer<NSString?>?
    ) -> Any? {
        errorString?.pointee = nil
        do {
            return try propertyList(from: data, options: opt, format: format)
        } catch {
            errorString?.pointee = description(of: error)
            return nil
        }
    }

    private static func isWritable(_ format: PropertyListFormat) -> Bool {
        format == .xml || format == .binary
    }

    private static func written(_ plist: AnyObject, _ format: PropertyListFormat) -> Data? {
        format == .xml ? PropertyListXMLWriter.data(of: plist) : BinaryPropertyListWriter.data(of: plist)
    }

    private static func description(of error: any Error) -> NSString? {
        ((error as NSError).userInfo[NSDebugDescriptionErrorKey] as? String).map { $0 as NSString }
    }
}

// MARK: - Types

// PropertyList.md N18. swift-foundation's framework bridge boxes Decimal
// as NSDecimalNumber, which retains its own identity in the binary object table.
internal func propertyListNumber(_ object: AnyObject) -> NSNumber? {
    if let number = object as? NSNumber { return number }
    return (object as? Decimal).map(NSDecimalNumber.init(decimal:))
}

/// The classes that are one type with a Core Foundation one, by the list of
/// https://developer.apple.com/library/archive/documentation/General/Conceptual/CocoaEncyclopedia/Toll-FreeBridgin/Toll-FreeBridgin.html:
/// a message about an object names that type. Any other object is of the type `CFType`.
private let bridgedClasses = [
    ("NSArray", "CFArray"), ("NSAttributedString", "CFAttributedString"), ("NSCalendar", "CFCalendar"),
    ("NSCharacterSet", "CFCharacterSet"), ("NSData", "CFData"), ("NSDate", "CFDate"), ("NSDictionary", "CFDictionary"),
    ("NSError", "CFError"), ("NSLocale", "CFLocale"), ("NSNull", "CFNull"), ("NSInputStream", "CFReadStream"),
    ("NSTimer", "CFRunLoopTimer"), ("NSSet", "CFSet"), ("NSString", "CFString"), ("NSTimeZone", "CFTimeZone"),
    ("NSURL", "CFURL"), ("NSOutputStream", "CFWriteStream"),
]

internal func coreFoundationName(of object: AnyObject) -> String {
    if let number = propertyListNumber(object) {
        return number.isBoolean ? "CFBoolean" : "CFNumber"
    }
    for (name, coreName) in bridgedClasses {
        if let bridged = objc_lookUpClass(name), object.isKind(of: bridged) {
            return coreName
        }
    }
    return "CFType"
}

// MARK: - Files

/// The XML form of an array or a dictionary, which is what their members that write a file write.
internal func fileContents(of container: AnyObject) throws -> Data {
    try PropertyListSerialization.data(fromPropertyList: container, format: .xml, options: 0)
}

/// The property list in the data of a file when its root is of the type, or the error of a file that
/// holds something else.
internal func container<Container: AnyObject>(_ type: Container.Type, in data: Data) throws -> Container {
    guard let container = try? PropertyListSerialization.propertyList(from: data, format: nil) as? Container else {
        throw NSError(domain: NSCocoaErrorDomain, code: CocoaError.Code.fileReadCorruptFile.rawValue)
    }
    return container
}
