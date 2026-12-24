// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_compile_constants(_ r: Recorder) {
    let codes: [OSStatus] = [errSecSuccess, errSecItemNotFound, errSecDuplicateItem, errSecParam]
    let keys: [CFString] = [
        kSecClass, kSecClassGenericPassword, kSecAttrService, kSecAttrAccount, kSecValueData,
        kSecAttrAccessible, kSecAttrAccessibleWhenUnlocked, kSecAttrAccessibleAfterFirstUnlock,
        kSecAttrAccessibleWhenUnlockedThisDeviceOnly, kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly, kSecMatchLimit, kSecMatchLimitOne,
        kSecMatchLimitAll, kSecReturnData, kSecReturnAttributes, kSecReturnRef, kSecReturnPersistentRef,
    ]
    _ = (codes, keys)
    r.record("compiles", true)
}
