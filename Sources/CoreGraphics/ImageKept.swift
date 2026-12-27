// SPDX-License-Identifier: Apache-2.0

// The samples of the images last scaled or tiled, so that a picture that is taken again samples none
// (docs/spec/SwiftUI/PictureCost.md, "What is kept").
internal import NashiRuntime
internal import FoundationEssentials
internal import Synchronization

extension ImagePixels {
    /// All that a sample of the image follows from, its bytes among them: an image that changes finds
    /// nothing kept, and one that is made anew from the same bytes finds what was kept.
    struct Identity: Equatable {
        let layout: [Int]
        let flags: [Bool]
        let numbers: [Double]
        let table: [UInt8]?
        let colorimetry, target: Colorimetry
        // Last, so that keys that differ elsewhere are told apart without comparing them.
        let bytes: Data
    }
}

/// All that the samples of one draw follow from, and which of them are taken.
struct SampledImageKey: Equatable {
    /// The rectangle, the transform to device space, the alpha and what places a source map's samples.
    let numbers: [UInt64]
    /// The bitmap's size and the ways of drawing that choose samples.
    let ways: [Int]
    let source: ImagePixels.Identity
    /// The draw coverage and clip within the box.
    let coverage: [UInt8]?
    let clip: [UInt8]?

    var byteCount: Int {
        source.bytes.count + (source.table?.count ?? 0) + (coverage?.count ?? 0) + (clip?.count ?? 0)
            + numbers.count * MemoryLayout<UInt64>.stride + ways.count * MemoryLayout<Int>.stride
    }
}

/// The premultiplied RGBA words of a draw over a box of the bitmap, the top row first, zero where
/// nothing was sampled.
struct SampledImage {
    let left, top, width, height: Int
    /// Empty until the draw's first sample.
    var words: [UInt32] = []

    /// The box of what `coverage` leaves of a bitmap, all of it without one.
    init(coverage: [UInt8]?, width: Int, height: Int) {
        var first = width, end = 0, above = height, below = 0
        if let coverage {
            for row in 0..<height {
                guard let reached = CGContext.reach(of: coverage, row: row, width: width) else { continue }
                (first, end) = (min(first, reached.lowerBound), max(end, reached.upperBound))
                (above, below) = (min(above, row), row + 1)
            }
        } else {
            (first, end, above, below) = (0, width, 0, height)
        }
        (left, self.width) = first < end ? (first, end - first) : (0, 0)
        (top, self.height) = above < below ? (above, below - above) : (0, 0)
    }

    /// The bytes of the box in a mask of the whole bitmap, `rowsOf` bytes a row.
    func part(of mask: [UInt8], rowsOf stride: Int) -> [UInt8] {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(width * height)
        for row in top..<top + height { bytes += mask[(row * stride + left)..<(row * stride + left + width)] }
        return bytes
    }

    /// Takes the sample of a pixel inside the box.
    subscript(column: Int, row: Int) -> UInt32 {
        get { words[(row - top) * width + column - left] }
        set { words[(row - top) * width + column - left] = newValue }
    }
}

enum SampledImagesKept {
    // Bounds on the memory kept, not observed limits.
    private static let capacity = 1 << 26
    private static let entries = 512

    private static let kept = Mutex<(entries: [(key: SampledImageKey, image: SampledImage)], bytes: Int)>(([], 0))

    private static func cost(_ key: SampledImageKey, _ image: SampledImage) -> Int {
        image.words.count * MemoryLayout<UInt32>.stride + key.byteCount
    }

    static func fits(_ box: SampledImage, source: ImagePixels.Identity, hasCoverage: Bool, hasClip: Bool) -> Bool {
        let bytesPerSample = MemoryLayout<UInt32>.stride + (hasCoverage ? 1 : 0) + (hasClip ? 1 : 0)
        return box.width > 0 && box.height > 0
            && source.bytes.count <= capacity
            && box.width * box.height <= (capacity - source.bytes.count) / bytesPerSample
    }

    static func image(for key: SampledImageKey) -> SampledImage? {
        kept.withLock { kept in
            guard let index = kept.entries.lastIndex(where: { $0.key == key }) else { return nil }
            let entry = kept.entries.remove(at: index)
            kept.entries.append(entry)
            return entry.image
        }
    }

    static func keep(_ image: SampledImage, for key: SampledImageKey) {
        let cost = cost(key, image)
        guard cost <= capacity else { return }
        kept.withLock { kept in
            if let index = kept.entries.lastIndex(where: { $0.key == key }) {
                let previous = kept.entries.remove(at: index)
                kept.bytes -= Self.cost(previous.key, previous.image)
            }
            kept.entries.append((key, image))
            kept.bytes += cost
            while kept.bytes > capacity || kept.entries.count > entries {
                let dropped = kept.entries.removeFirst()
                kept.bytes -= Self.cost(dropped.key, dropped.image)
            }
        }
    }
}
