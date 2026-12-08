// SPDX-License-Identifier: Apache-2.0
// E1: a read error caught as Error: the NSError domain and code, and the CocoaError view of the same error.
import Foundation
import ProbeKit

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

func probe_Foundation_PropertyList_e1_read_error_bridging(_ r: Recorder) {
    do {
        _ = try PropertyListSerialization.propertyList(from: utf8("<<<<"), options: [], format: nil)
        r.record("threw", false)
    } catch {
        r.record("threw", true)
        let n = error as NSError
        r.record("domain", n.domain)
        r.record("code", n.code)
        r.record("is_cocoa_error", error is CocoaError)
        r.record("cocoa_code", (error as? CocoaError)?.errorCode)
        r.record("cocoa_userinfo_count", (error as? CocoaError)?.userInfo.count)
        r.record("nserror_userinfo_count", n.userInfo.count)
    }
}
