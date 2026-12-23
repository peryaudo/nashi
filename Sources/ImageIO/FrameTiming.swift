// SPDX-License-Identifier: Apache-2.0
import CoreGraphics

/// The timing dictionary of a GIF or WebP frame, whose keys the two formats share.
/// U20: a delay of 10 ms or less shows as 100 ms.
func frameTiming(_ delay: Double) -> PropertyValues {
    [
        kCGImagePropertyGIFDelayTime: delay <= 0.01 ? 0.1 : delay,
        kCGImagePropertyGIFUnclampedDelayTime: delay,
    ]
}
