// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p6_isAbsolutePath_h_Tother(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("isAbsolutePath", ns("~root/x").isAbsolutePath)
}
