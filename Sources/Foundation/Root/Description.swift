// SPDX-License-Identifier: Apache-2.0
// Class descriptions use the runtime name (docs/spec/Foundation/NSObject.md, S5).
// The description of an instance of the root class: the name of its class and its address
// between angle brackets, as `description` of NSObject in swiftlang/swift-corelibs-foundation
// (Sources/Foundation/NSObject.swift) makes it; `debugDescription` answers the same there.
//
// `class_getName` in apple-oss-distributions/objc4 (runtime/objc-runtime-new.mm) gives
// `Module.Class` for top-level Swift classes. The nested, local, private and generic
// classes in docs/spec/Foundation/URLComponents.md, A30 keep their mangled names.

import ObjectiveC

@_cdecl("_NashiFoundationDescribe")
internal func describe(_ object: AnyObject) -> NSString {
    if let cls = object as? AnyClass {
        return NSStringFromClass(cls)._bridgeToObjectiveC()
    }
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    let identity = "<\(NSStringFromClass(Swift.type(of: object))): 0x\(address)>"
    // NSCoding.md Y16. A printed reference identifies the object table entry.
    if let reference = object as? KeyedArchiverUID {
        return "\(identity) {value = \(reference.value)}"._bridgeToObjectiveC()
    }
    return identity._bridgeToObjectiveC()
}

public func NSStringFromClass(_ aClass: AnyClass) -> String {
    String(cString: class_getName(kvoOriginalClass(aClass)))
}
