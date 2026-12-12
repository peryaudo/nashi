// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_applyingTransform_hiraganaToKatakana_reverse(_ r: Recorder) {
    r.record("value", "カタカナ".applyingTransform(StringTransform.hiraganaToKatakana, reverse: true))
}
