// SPDX-License-Identifier: Apache-2.0
// The description of an instance of the root class: the name of its class and its address
// between angle brackets, as `description` of NSObject in swiftlang/swift-corelibs-foundation
// (Sources/Foundation/NSObject.swift) makes it; `debugDescription` answers the same there. A
// class written in Swift is named with its module, as
// https://developer.apple.com/documentation/foundation/nsstringfromclass(_:) names one.

import ObjectiveC

@_cdecl("_NashiFoundationDescribe")
internal func describe(_ object: AnyObject) -> NSString {
    let type: AnyClass = Swift.type(of: object)
    let runtimeName = String(cString: class_getName(type))
    let name = runtimeName.hasPrefix("_Tt") ? _typeName(type, qualified: true) : runtimeName
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    return "<\(name): 0x\(address)>"._bridgeToObjectiveC()
}
