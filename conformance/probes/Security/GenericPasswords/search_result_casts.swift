// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_search_result_casts(_ r: Recorder) {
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
    let s = "probe.search_result_casts"
    wipe([s])
    r.record("add", add(item([svc: s, acct: "vera", val: bytes("cast")])))
    func result(_ extra: [String: Any]) -> CFTypeRef? {
        var found: CFTypeRef?
        _ = SecItemCopyMatching(item([svc: s]).merging(extra) { $1 } as CFDictionary, &found)
        return found
    }
    let data = result([retData: true])
    r.record("data_as_data", (data as? Data).map { String(decoding: $0, as: UTF8.self) })
    r.record("data_as_dictionary", (data as? [String: Any]) != nil)
    let one = result([retAttrs: true])
    r.record("attributes_account", (one as? [String: Any])?[acct] as? String)
    r.record("attributes_as_data", (one as? Data) != nil)
    let many = result([retAttrs: true, limit: kSecMatchLimitAll])
    r.record("array_count", (many as? [[String: Any]])?.count)
    r.record("array_account", (many as? [[String: Any]])?.first?[acct] as? String)
    wipe([s])
}
