// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_add_absent_service_or_account(_ r: Recorder) {
    let cls = kSecClass as String
    let svc = kSecAttrService as String
    let acct = kSecAttrAccount as String
    let val = kSecValueData as String
    let acc = kSecAttrAccessible as String
    let limit = kSecMatchLimit as String
    let retData = kSecReturnData as String
    let retAttrs = kSecReturnAttributes as String
    func item(_ extra: [String: Any]) -> [String: Any] {
        var query: [String: Any] = [kSecClass as String: kSecClassGenericPassword]
        for (key, value) in extra { query[key] = value }
        return query
    }
    func bytes(_ text: String) -> Data { Data(text.utf8) }
    func wipe(_ services: [String]) {
        for service in services {
            _ = SecItemDelete(item([kSecAttrService as String: service]) as CFDictionary)
        }
    }
    func add(_ query: [String: Any]) -> Int { Int(SecItemAdd(query as CFDictionary, nil)) }
    func delete(_ query: [String: Any]) -> Int { Int(SecItemDelete(query as CFDictionary)) }
    func kind(_ value: Any) -> String {
        if let data = value as? Data { return data.isEmpty ? "data_empty" : "data" }
        if value is String { return "string" }
        if value is [Any] { return "array" }
        if value is [String: Any] { return "dictionary" }
        if value is Date { return "date" }
        if let number = value as? NSNumber {
            return CFGetTypeID(number as CFTypeRef) == CFBooleanGetTypeID() ? "bool" : "number"
        }
        return "other"
    }
    func describe(_ value: Any?) -> Any {
        guard let value = value else { return "nil" }
        if let data = value as? Data { return ["data": data.map { Int($0) }] }
        if let text = value as? String { return ["string": text] }
        if let list = value as? [Any] { return list.map { describe($0) } }
        if let fields = value as? [String: Any] {
            let stable = [kSecClass as String, kSecAttrService as String, kSecAttrAccount as String,
                          kSecValueData as String, kSecAttrAccessible as String, "sync", "tomb"]
            var out: [String: Any] = [:]
            for (key, field) in fields {
                if !stable.contains(key) {
                    out[key] = kind(field)
                } else if let number = field as? NSNumber {
                    out[key] = [kind(field): number.intValue]
                } else {
                    out[key] = describe(field)
                }
            }
            return out
        }
        return kind(value)
    }
    func copy(_ query: [String: Any]) -> [String: Any] {
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        return ["status": Int(status), "result": describe(result)]
    }
    let s = "probe.add_absent"
    let lone = "probe.add_absent.lone"
    wipe([s])
    _ = delete(item([acct: lone]))
    r.record("no_service", add(item([acct: lone, val: bytes("a")])))
    r.record("no_service_again", add(item([acct: lone, val: bytes("b")])))
    r.record("empty_service", add(item([svc: "", acct: lone, val: bytes("c")])))
    r.record("no_service_attributes", copy(item([acct: lone, retAttrs: true])))
    r.record("no_account", add(item([svc: s, val: bytes("a")])))
    r.record("no_account_again", add(item([svc: s, val: bytes("b")])))
    r.record("empty_account", add(item([svc: s, acct: "", val: bytes("c")])))
    r.record("no_account_attributes", copy(item([svc: s, retAttrs: true])))
    r.record("empty_account_search", copy(item([svc: s, acct: "", retData: true])))
    wipe([s])
    _ = delete(item([acct: lone]))
}
