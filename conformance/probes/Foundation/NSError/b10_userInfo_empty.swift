// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b10_userInfo_empty_Plain: Error {
    case a
}

enum PE_b10_userInfo_empty_Custom: CustomNSError {
    case a
}

func probe_Foundation_NSError_b10_userInfo_empty(_ r: Recorder) {
    r.record("plain_count", (PE_b10_userInfo_empty_Plain.a as NSError).userInfo.count)
    r.record("custom_count", (PE_b10_userInfo_empty_Custom.a as NSError).userInfo.count)
}
