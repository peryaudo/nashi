// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_case(_ r: Recorder) {
    r.record("value", "HeLLo WORLD".folding(options: .caseInsensitive, locale: nil))
}
