// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGImageDestination_consumer(_ r: Recorder) {
    let _: (CGDataConsumer, CFString, Int, CFDictionary?) -> CGImageDestination? = CGImageDestinationCreateWithDataConsumer
    r.record("compiles", true)
}
