// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p5_deletingPathExtension_Dtiff(_ r: Recorder) {
    let text: String = ".tiff"
    let bridged = text as NSString
    r.record("deletingPathExtension", bridged.deletingPathExtension)
}
