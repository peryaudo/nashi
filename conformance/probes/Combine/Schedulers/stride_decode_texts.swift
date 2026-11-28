// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: JSONDecoder applied to the texts 5, {"magnitude":5}, 5.5, and "5": whether each decodes, and magnitude (memo item S14).
import Combine
import Foundation
import ProbeKit

func probe_Combine_Schedulers_stride_decode_texts(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let decoder = JSONDecoder()
    let texts = ["5", "{\"magnitude\":5}", "5.5", "\"5\""]
    var decodes: [Bool] = []
    var magnitudes: [Int] = []
    for text in texts {
        let stride = try? decoder.decode(Stride.self, from: Data(text.utf8))
        decodes.append(stride != nil)
        magnitudes.append(stride?.magnitude ?? 0)
    }
    r.record("texts", texts)
    r.record("decodes", decodes)
    r.record("magnitudes", magnitudes)
}
