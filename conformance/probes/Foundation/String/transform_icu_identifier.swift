// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_icu_identifier(_ r: Recorder) {
    r.record("upper", "mixed Case".applyingTransform(StringTransform("Any-Upper"), reverse: false))
    r.record("rawValue", StringTransform("Any-Upper").rawValue)
}
