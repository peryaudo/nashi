// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_compile_functions(_ r: Recorder) {
    let add: (CFDictionary, UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus = SecItemAdd
    let copyMatching: (CFDictionary, UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus = SecItemCopyMatching
    let update: (CFDictionary, CFDictionary) -> OSStatus = SecItemUpdate
    let delete: (CFDictionary) -> OSStatus = SecItemDelete
    let status: Int32.Type = OSStatus.self
    func casts(_ result: CFTypeRef?) {
        _ = result as? Data
        _ = result as? [String: Any]
        _ = result as? [[String: Any]]
    }
    _ = (add, copyMatching, update, delete, status, casts)
    r.record("compiles", true)
}
