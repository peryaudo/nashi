// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_b10_userInfo_empty_other_Plain: Error {
    let x = 1
}

final class PE_b10_userInfo_empty_other_Custom: CustomNSError {
    let x = 1
}

func probe_Foundation_NSError_b10_userInfo_empty_other(_ r: Recorder) {
    r.record("plain_count", (PE_b10_userInfo_empty_other_Plain() as NSError).userInfo.count)
    r.record("custom_count", ((PE_b10_userInfo_empty_other_Custom() as any Error) as NSError).userInfo.count)
}
