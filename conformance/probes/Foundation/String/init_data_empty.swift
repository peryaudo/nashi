// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_empty(_ r: Recorder) {
    r.record("utf8", String(data: Data(), encoding: .utf8))
    r.record("utf16", String(data: Data(), encoding: .utf16))
    r.record("ascii", String(data: Data(), encoding: .ascii))
}
