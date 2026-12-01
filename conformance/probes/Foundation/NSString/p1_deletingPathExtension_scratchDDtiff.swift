// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_deletingPathExtension_scratchDDtiff(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("deletingPathExtension", ns("scratch..tiff").deletingPathExtension)
}
