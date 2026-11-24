// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_to_xml_hex_ascii_kept(_ r: Recorder) {
    r.record("value", "a<b>&\u{E9}".applyingTransform(.toXMLHex, reverse: false))
}
