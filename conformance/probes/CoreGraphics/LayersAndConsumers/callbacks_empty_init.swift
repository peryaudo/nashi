// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_callbacks_empty_init(_ r: Recorder) {
    let callbacks = CGDataConsumerCallbacks()
    r.record("noPutBytes", callbacks.putBytes == nil)
    r.record("noRelease", callbacks.releaseConsumer == nil)
}
