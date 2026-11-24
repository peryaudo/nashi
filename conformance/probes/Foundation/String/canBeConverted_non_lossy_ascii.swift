// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_non_lossy_ascii(_ r: Recorder) {
    r.record("value", "\u{3042}\u{1F600}".canBeConverted(to: .nonLossyASCII))
}
