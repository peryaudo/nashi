// SPDX-License-Identifier: Apache-2.0
// E1: a read error of a truncated binary input caught as Error: the NSError and CocoaError views.
import Foundation
import ProbeKit

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

func probe_Foundation_PropertyList_e1_read_error_bridging_other(_ r: Recorder) {
    do {
        _ = try PropertyListSerialization.propertyList(from: utf8("bplist00"), options: [], format: nil)
        r.record("threw", false)
    } catch {
        r.record("threw", true)
        let n = error as NSError
        r.record("domain", n.domain)
        r.record("code", n.code)
        r.record("is_cocoa_error", error is CocoaError)
        r.record("cocoa_code", (error as? CocoaError)?.errorCode)
    }
}
