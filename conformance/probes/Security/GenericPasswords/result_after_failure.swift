// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_result_after_failure(_ r: Recorder) {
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
    let s = "probe.result_after_failure"
    wipe([s])
    let query = item([svc: s, acct: "mia"])
    let marker = NSString(string: "marker")
    func held(_ request: [String: Any]) -> [String: Any] {
        var result: CFTypeRef? = marker
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        return ["status": Int(status), "result": describe(result)]
    }
    r.record("missing", held(query.merging([retData: true]) { $1 }))
    r.record("malformed", held([:]))
    r.record("add", add(query.merging([val: bytes("secret")]) { $1 }))
    r.record("success_without_return", held(query))
    r.record("nil_pointer_data", Int(SecItemCopyMatching(query.merging([retData: true]) { $1 } as CFDictionary, nil)))
    r.record("nil_pointer_plain", Int(SecItemCopyMatching(query as CFDictionary, nil)))
    var duplicate: CFTypeRef? = marker
    let status = SecItemAdd(query.merging([retData: true]) { $1 } as CFDictionary, &duplicate)
    r.record("duplicate_add", ["status": Int(status), "result": describe(duplicate)])
    wipe([s])
}
