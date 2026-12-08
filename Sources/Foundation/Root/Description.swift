// SPDX-License-Identifier: Apache-2.0
// The description of an instance of the root class: the name of its class and its address
// between angle brackets, as `description` of NSObject in swiftlang/swift-corelibs-foundation
// (Sources/Foundation/NSObject.swift) makes it; `debugDescription` answers the same there. A
// class written in Swift is named with its module, as
// https://developer.apple.com/documentation/foundation/nsstringfromclass(_:) names one, and a
// class given an Objective-C name by `@objc(<name>)` by that name.

import ObjectiveC

@_cdecl("_NashiFoundationDescribe")
internal func describe(_ object: AnyObject) -> NSString {
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    return "<\(NSStringFromClass(Swift.type(of: object))): 0x\(address)>"._bridgeToObjectiveC()
}

public func NSStringFromClass(_ aClass: AnyClass) -> String {
    let runtimeName = String(cString: class_getName(aClass))
    return runtimeName.hasPrefix("_Tt") ? _typeName(aClass, qualified: true) : runtimeName
}
