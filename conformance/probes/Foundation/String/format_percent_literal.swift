// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_percent_literal(_ r: Recorder) {
    r.record("value", String(format: "100%% of %d", 7))
}
