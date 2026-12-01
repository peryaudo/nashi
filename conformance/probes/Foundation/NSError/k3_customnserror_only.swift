// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_k3_customnserror_only_E: CustomNSError {
    case a
}

func probe_Foundation_NSError_k3_customnserror_only(_ r: Recorder) {
    r.record("errorUserInfo_count", PE_k3_customnserror_only_E.a.errorUserInfo.count)
}
