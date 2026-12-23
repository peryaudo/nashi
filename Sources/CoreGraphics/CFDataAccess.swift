// SPDX-License-Identifier: Apache-2.0
// What CoreGraphics and the modules above it do with a CFData (include/CoreGraphics/CFData.h).
// The object is an NSData of Foundation, which this module lies below, so it is messaged by
// selector and its class is looked up when the process runs.

package import FoundationEssentials
import Glibc
import ObjectiveC

/// The function that answers `selector` for `object`, to be called as one of type `F`.
private func method<F>(_ object: AnyObject, _ selector: Selector, as type: F.Type) -> F {
    guard let implementation = class_getMethodImplementation(object_getClass(object), selector) else {
        fatalError("CFData: an object does not answer a message")
    }
    return unsafeBitCast(implementation, to: type)
}

private func dataClass() -> AnyClass {
    // A process that never loaded Foundation has the class only once it is opened.
    if objc_getClass("NSData") == nil, dlopen("libFoundation.so", RTLD_NOW | RTLD_GLOBAL) == nil {
        fatalError("CFData: libFoundation.so cannot be loaded")
    }
    guard let found = objc_getClass("NSData") as? AnyClass else {
        fatalError("CFData: the class NSData is missing")
    }
    return found
}

extension CFData {
    package var nashiLength: Int {
        let selector = sel_registerName("length")
        return method(self, selector, as: (@convention(c) (AnyObject, Selector) -> Int).self)(self, selector)
    }

    /// The address of the object's own bytes, null where it holds none.
    package var nashiBytePointer: UnsafeRawPointer? {
        let selector = sel_registerName("bytes")
        return method(self, selector, as: (@convention(c) (AnyObject, Selector) -> UnsafeRawPointer?).self)(self, selector)
    }

    /// Whether the object's bytes can change: it is an NSMutableData.
    package var nashiIsMutable: Bool {
        guard let mutable = objc_getClass("NSMutableData") as? AnyClass else {
            fatalError("CFData: the class NSMutableData is missing")
        }
        var type: AnyClass? = object_getClass(self)
        while let current = type, current != mutable {
            type = class_getSuperclass(current)
        }
        return type != nil
    }

    /// The bytes as they are now, in a value that owns its copy.
    package var nashiData: Data {
        let count = nashiLength
        guard count > 0, let bytes = nashiBytePointer else { return Data() }
        return Data(bytes: bytes, count: count)
    }

    /// An immutable data object with a copy of the bytes.
    package static func nashiCopy(of data: Data) -> CFData {
        let type: AnyObject = dataClass()
        let allocate = sel_registerName("alloc")
        let allocated = method(type, allocate, as: (@convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>).self)(type, allocate)
        let initialize = sel_registerName("initWithBytes:length:")
        let object = allocated.takeUnretainedValue()
        let initializer = method(object, initialize, as: (@convention(c) (Unmanaged<AnyObject>, Selector, UnsafeRawPointer?, Int) -> Unmanaged<AnyObject>).self)
        let made = data.withUnsafeBytes { initializer(allocated, initialize, $0.baseAddress, $0.count) }
        return unsafeBitCast(made.takeRetainedValue(), to: CFData.self)
    }
}

/// CFMutableData is a subclass of CFData here and takes the conformance from it.
extension CFData: Hashable {
    public static func == (lhs: CFData, rhs: CFData) -> Bool { lhs === rhs || lhs.nashiData == rhs.nashiData }
    public func hash(into hasher: inout Hasher) { hasher.combine(nashiData) }
}
