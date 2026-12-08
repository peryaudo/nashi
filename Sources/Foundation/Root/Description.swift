// SPDX-License-Identifier: Apache-2.0
// The description of an instance of the root class: the name of its class and its address
// between angle brackets, as `description` of NSObject in swiftlang/swift-corelibs-foundation
// (Sources/Foundation/NSObject.swift) makes it; `debugDescription` answers the same there.
//
// The name of a class is what `class_getName` of apple-oss-distributions/objc4, vendored in
// ThirdParty/objc4, answers: a top-level Swift class reads `Module.Class`, and every other Swift
// class keeps its mangled name
// (docs/spec/Foundation/URLComponents.md, A30).

import ObjectiveC

@_cdecl("_NashiFoundationDescribe")
internal func describe(_ object: AnyObject) -> NSString {
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    return "<\(NSStringFromClass(Swift.type(of: object))): 0x\(address)>"._bridgeToObjectiveC()
}

public func NSStringFromClass(_ aClass: AnyClass) -> String {
    String(cString: class_getName(aClass))
}
