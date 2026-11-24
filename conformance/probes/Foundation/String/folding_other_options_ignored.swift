// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_other_options_ignored(_ r: Recorder) {
    r.record("value", "File10 ABC".folding(options: [.numeric, .backwards, .anchored, .literal], locale: nil))
}
