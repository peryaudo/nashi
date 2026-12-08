// SPDX-License-Identifier: Apache-2.0
// E1: a write error caught as Error: the NSError domain and code, and the CocoaError view of the same error.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_e1_write_error_bridging(_ r: Recorder) {
    do {
        _ = try PropertyListSerialization.data(fromPropertyList: NSNull(), format: .xml, options: 0)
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
