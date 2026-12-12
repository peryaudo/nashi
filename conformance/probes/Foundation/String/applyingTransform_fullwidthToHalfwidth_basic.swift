// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_applyingTransform_fullwidthToHalfwidth_basic(_ r: Recorder) {
    r.record("value", "ＡＢＣ１２３".applyingTransform(StringTransform.fullwidthToHalfwidth, reverse: false))
}
