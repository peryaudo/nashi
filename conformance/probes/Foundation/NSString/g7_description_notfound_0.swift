// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g7_description_notfound_0(_ r: Recorder) {
    r.record("description", NSRange(location: NSNotFound, length: 0).description)
}
