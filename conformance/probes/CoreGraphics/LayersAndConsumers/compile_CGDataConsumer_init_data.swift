// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGDataConsumer_init_data(_ r: Recorder) {
    let _: (CFMutableData) -> CGDataConsumer? = CGDataConsumer.init(data:)
    r.record("compiles", true)
}
