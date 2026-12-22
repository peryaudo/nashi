// SPDX-License-Identifier: Apache-2.0
// U17: identifiers of an unscheduled timer and of streams.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_type_id_timer_and_stream_kinds(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("object", NSObject()),
        ("timer", Timer(timeInterval: 100, repeats: false) { _ in }),
        ("input_stream", InputStream(data: Data([1]))),
        ("output_stream", OutputStream(toMemory: ())),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
