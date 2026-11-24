// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_to_unicode_name_letters(_ r: Recorder) {
    r.record("value", "\u{E9}\u{3042}".applyingTransform(.toUnicodeName, reverse: false))
}
