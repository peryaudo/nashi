// SPDX-License-Identifier: Apache-2.0

// CoreFoundation is built by Sources/ObjCRuntime/build-frameworks. It shows the Core Foundation
// type names that CoreGraphics declares, and declares functions over them.
@_exported import typealias CoreGraphics.CFData
@_exported import typealias CoreGraphics.CFDictionary
@_exported import typealias CoreGraphics.CFIndex
@_exported import typealias CoreGraphics.CFString
@_exported import typealias CoreGraphics.CFTypeID
@_exported import typealias CoreGraphics.CFTypeRef
@_exported import typealias CoreGraphics.CFURL
internal import Foundation
public import FoundationEssentials
internal import NashiRuntime
internal import Synchronization

/// The types of the values that several classes stand for. The numbers are Nashi's own; only their equality
/// means anything (docs/spec/CoreFoundation/Basics.md).
private enum ObjectType: CFTypeID {
    case string = 1, number, boolean, data, array, dictionary, url, attributedString, object
}

/// The other classes of Foundation that are Core Foundation types (CFNull and the toll-free bridged
/// ones): each is a type with its subclasses.
private var otherBridgedClasses: [AnyClass] {
    [NSCalendar.self, NSCharacterSet.self, NSDate.self, NSError.self, NSLocale.self, NSNull.self,
     NSSet.self, NSTimeZone.self, Timer.self, InputStream.self, OutputStream.self]
}

/// The modules by name, since CoreText is built above this one.
private let coreFoundationModules: Set<String> = ["CoreGraphics", "CoreText", "ImageIO"]

public func CFGetTypeID(_ cf: CFTypeRef!) -> CFTypeID {
    guard let object: AnyObject = cf else { nashiUnimplemented("CFGetTypeID") }
    let type: ObjectType
    switch object {
    case is NSString: type = .string
    // Every number made from a Bool is one of two objects.
    case is NSNumber: type = object === NSNumber(value: true) || object === NSNumber(value: false) ? .boolean : .number
    case is NSData: type = .data
    case is NSArray: type = .array
    case is NSDictionary: type = .dictionary
    case is NSURL: type = .url
    case is NSAttributedString: type = .attributedString
    // A mutable path is of the path's type.
    case is CGPath: return UInt(bitPattern: ObjectIdentifier(CGPath.self))
    case let other as NSObject:
        if let bridged = otherBridgedClasses.first(where: { other.isKind(of: $0) }) {
            return UInt(bitPattern: ObjectIdentifier(bridged))
        }
        type = .object
    // The Swift classes of these modules are Core Foundation types, numbered as
    // CGImageSourceGetTypeID() numbers an image source.
    case _ where coreFoundationModules.contains(String(String(reflecting: Swift.type(of: object)).prefix { $0 != "." })):
        return UInt(bitPattern: ObjectIdentifier(Swift.type(of: object)))
    // Objects that are of no Core Foundation type share one number.
    default: type = .object
    }
    return type.rawValue
}

/// `data as CFData` is an object on iOS and a value here (ADR-0266).
@_disfavoredOverload
public func CFGetTypeID(_ cf: CFData!) -> CFTypeID {
    guard let cf else { nashiUnimplemented("CFGetTypeID") }
    return CFGetTypeID(cf as AnyObject)
}

public func CFBooleanGetTypeID() -> CFTypeID {
    ObjectType.boolean.rawValue
}

public func CFDataGetTypeID() -> CFTypeID {
    ObjectType.data.rawValue
}

public func CFDataGetLength(_ theData: CFData!) -> CFIndex {
    guard let theData else { nashiUnimplemented("CFDataGetLength") }
    return theData.count
}

/// Copies of the bytes that a data value may hold inside itself, one for each content, never
/// freed: a pointer to them stays valid however long the caller holds the value.
private let shortContents = Mutex<[[UInt8]: UInt]>([:])

public func CFDataGetBytePtr(_ theData: CFData!) -> UnsafePointer<UInt8>! {
    guard let theData else { nashiUnimplemented("CFDataGetBytePtr") }
    if theData.isEmpty {
        return nil
    }
    // Longer bytes cannot lie in the value: they are in storage that the value keeps alive.
    if theData.count > MemoryLayout<Data>.size {
        return theData.withUnsafeBytes { $0.bindMemory(to: UInt8.self).baseAddress }
    }
    // A key of its own: a short `Data` may be a slice that keeps a larger buffer alive.
    let bytes = [UInt8](theData)
    let address = shortContents.withLock { contents in
        if let address = contents[bytes] {
            return address
        }
        let copy = UnsafeMutablePointer<UInt8>.allocate(capacity: bytes.count)
        copy.initialize(from: bytes, count: bytes.count)
        let address = UInt(bitPattern: copy)
        contents[bytes] = address
        return address
    }
    return UnsafePointer(bitPattern: address)
}
