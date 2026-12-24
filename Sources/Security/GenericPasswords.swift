// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Security/GenericPasswords (docs/spec/Security/GenericPasswords.md),
// from https://developer.apple.com/documentation/security/secitemadd(_:_:) and the pages of the
// other members. OSStatus is the SInt32 of CFBase.h in swift-corelibs-foundation.
@_exported import Foundation
internal import NashiRuntime

public typealias OSStatus = Int32

public func SecItemAdd(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
    nashiUnimplemented("SecItemAdd")
}

public func SecItemCopyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
    nashiUnimplemented("SecItemCopyMatching")
}

public func SecItemUpdate(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus {
    nashiUnimplemented("SecItemUpdate")
}

public func SecItemDelete(_ query: CFDictionary) -> OSStatus {
    nashiUnimplemented("SecItemDelete")
}

public var errSecSuccess: OSStatus { nashiUnimplemented("errSecSuccess") }
public var errSecItemNotFound: OSStatus { nashiUnimplemented("errSecItemNotFound") }
public var errSecDuplicateItem: OSStatus { nashiUnimplemented("errSecDuplicateItem") }
public var errSecParam: OSStatus { nashiUnimplemented("errSecParam") }

public var kSecClass: CFString { nashiUnimplemented("kSecClass") }
public var kSecClassGenericPassword: CFString { nashiUnimplemented("kSecClassGenericPassword") }
public var kSecAttrService: CFString { nashiUnimplemented("kSecAttrService") }
public var kSecAttrAccount: CFString { nashiUnimplemented("kSecAttrAccount") }
public var kSecValueData: CFString { nashiUnimplemented("kSecValueData") }

public var kSecAttrAccessible: CFString { nashiUnimplemented("kSecAttrAccessible") }
public var kSecAttrAccessibleWhenUnlocked: CFString { nashiUnimplemented("kSecAttrAccessibleWhenUnlocked") }
public var kSecAttrAccessibleAfterFirstUnlock: CFString { nashiUnimplemented("kSecAttrAccessibleAfterFirstUnlock") }
public var kSecAttrAccessibleWhenUnlockedThisDeviceOnly: CFString {
    nashiUnimplemented("kSecAttrAccessibleWhenUnlockedThisDeviceOnly")
}
public var kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly: CFString {
    nashiUnimplemented("kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly")
}
public var kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly: CFString {
    nashiUnimplemented("kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly")
}

public var kSecMatchLimit: CFString { nashiUnimplemented("kSecMatchLimit") }
public var kSecMatchLimitOne: CFString { nashiUnimplemented("kSecMatchLimitOne") }
public var kSecMatchLimitAll: CFString { nashiUnimplemented("kSecMatchLimitAll") }

public var kSecReturnData: CFString { nashiUnimplemented("kSecReturnData") }
public var kSecReturnAttributes: CFString { nashiUnimplemented("kSecReturnAttributes") }
public var kSecReturnRef: CFString { nashiUnimplemented("kSecReturnRef") }
public var kSecReturnPersistentRef: CFString { nashiUnimplemented("kSecReturnPersistentRef") }
