// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p4_pathExtension_h_dotdot_slash(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("pathExtension", ns("../").pathExtension)
}
