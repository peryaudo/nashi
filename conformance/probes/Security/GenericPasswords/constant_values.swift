// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_constant_values(_ r: Recorder) {
    r.record("class", kSecClass as String)
    r.record("class_generic", kSecClassGenericPassword as String)
    r.record("service", kSecAttrService as String)
    r.record("account", kSecAttrAccount as String)
    r.record("value_data", kSecValueData as String)
    r.record("accessible", kSecAttrAccessible as String)
    r.record("when_unlocked", kSecAttrAccessibleWhenUnlocked as String)
    r.record("after_first_unlock", kSecAttrAccessibleAfterFirstUnlock as String)
    r.record("when_unlocked_this_device", kSecAttrAccessibleWhenUnlockedThisDeviceOnly as String)
    r.record("after_first_unlock_this_device", kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly as String)
    r.record("when_passcode_set", kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly as String)
    r.record("match_limit", kSecMatchLimit as String)
    r.record("match_limit_one", kSecMatchLimitOne as String)
    r.record("match_limit_all", kSecMatchLimitAll as String)
    r.record("return_data", kSecReturnData as String)
    r.record("return_attributes", kSecReturnAttributes as String)
    r.record("return_ref", kSecReturnRef as String)
    r.record("return_persistent_ref", kSecReturnPersistentRef as String)
    r.record("errSecSuccess", Int(errSecSuccess))
    r.record("item_not_found", Int(errSecItemNotFound))
    r.record("duplicate_item", Int(errSecDuplicateItem))
    r.record("param", Int(errSecParam))
}
