// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x14_utf8String_round_trip(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = [ns("h\u{E9}llo"), ns("\u{1F600}")]
    r.record("round_trip_equal", texts.map { t -> Bool in
        withExtendedLifetime(t) {
            guard let p = t.utf8String, let back = NSString(utf8String: p) else { return false }
            return back.isEqual(to: t as String)
        }
    })
}
