// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_ascii_unchanged(_ r: Recorder) {
    r.record("stripDiacritics", "plain text".applyingTransform(.stripDiacritics, reverse: false))
    r.record("toLatin", "plain text".applyingTransform(.toLatin, reverse: false))
}
