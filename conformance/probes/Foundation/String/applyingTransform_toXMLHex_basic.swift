// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_applyingTransform_toXMLHex_basic(_ r: Recorder) {
    r.record("value", "aé".applyingTransform(StringTransform.toXMLHex, reverse: false))
}
