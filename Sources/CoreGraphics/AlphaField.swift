// SPDX-License-Identifier: Apache-2.0

// Black through a coarse field of alphas, stretched over a rectangle of user space: the soft
// shadows that QuartzCore draws under the shapes of a bar (QuartzCore/MaterialEdge.swift).
internal import CNashiPixman
internal import NashiRuntime
import Glibc

// Internal Swift ABI entry point. `field` holds `columns` by `rows` alphas, the first row at
// the rectangle's smallest y; it fades into nothing past the outer centers.
@_silgen_name("_NashiCompositeAlphaField")
@usableFromInline
internal func nashiCompositeAlphaField(_ context: CGContext, _ field: [UInt8], _ columns: Int, _ rows: Int,
                                       _ rect: CGRect) {
    context.compositeAlphaField(field, columns: columns, rows: rows, in: rect)
}

extension CGContext {
    fileprivate func compositeAlphaField(_ field: [UInt8], columns: Int, rows: Int, in rect: CGRect) {
        precondition(columns > 0 && rows > 0 && field.count == columns * rows && rect.width > 0 && rect.height > 0)
        // A transform without an inverse gives the rectangle no area.
        let transform = ctm, determinant = transform.a * transform.d - transform.b * transform.c
        let device = rect.applying(transform)
            .intersection(CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight))
        guard determinant != 0, determinant.isFinite, !device.isNull, !device.isEmpty else { return }
        let inverse = transform.inverted()
        // The field with a ring of zeros, so that a sample needs no test at its edges.
        let span = columns + 2
        var padded = [Float](repeating: 0, count: span * (rows + 2))
        for row in 0..<rows {
            for column in 0..<columns { padded[(row + 1) * span + column + 1] = Float(field[row * columns + column]) }
        }
        let left = Int(device.minX), right = Int(device.maxX.rounded(.up))
        // Device space has its origin at the bottom left; memory rows run downward.
        let top = pixelHeight - Int(device.maxY.rounded(.up)), bottom = pixelHeight - Int(device.minY)
        // The mask of those pixels alone, its rows padded to whole words for pixman.
        let width = right - left, height = bottom - top, stride = (width + 3) / 4 * 4
        var mask = [UInt8](repeating: 0, count: stride * height)
        // Cells of the padded field per point, and what one pixel along and down adds to them.
        let perX = Double(columns) / Double(rect.width), perY = Double(rows) / Double(rect.height)
        let acrossStep = Float(Double(inverse.a) * perX), downStep = Float(Double(inverse.b) * perY)
        let lastColumn = Float(columns + 1), lastRow = Float(rows + 1)
        padded.withUnsafeBufferPointer { cells in
            mask.withUnsafeMutableBufferPointer { bytes in
                for row in 0..<height {
                    let first = CGPoint(x: CGFloat(left) + 0.5, y: CGFloat(pixelHeight - 1 - top - row) + 0.5)
                        .applying(inverse)
                    var across = Float(Double(first.x - rect.minX) * perX + 0.5)
                    var down = Float(Double(first.y - rect.minY) * perY + 0.5)
                    for x in 0..<width {
                        if across >= 0 && across < lastColumn && down >= 0 && down < lastRow {
                            let column = Int(across), line = Int(down)
                            let s = across - Float(column), t = down - Float(line)
                            let cell = line * span + column
                            let near = cells[cell] + (cells[cell + 1] - cells[cell]) * s
                            let far = cells[cell + span] + (cells[cell + span + 1] - cells[cell + span]) * s
                            bytes[row * stride + x] = UInt8(near + (far - near) * t + 0.5)
                        }
                        across += acrossStep
                        down += downStep
                    }
                }
            }
        }
        composite(black: &mask, stride: stride, x: left, y: top, width: width, height: height)
    }

    // A screen's color bitmap takes the mask in one pass; `compositeCoverage`, which every other
    // bitmap uses, works run by run and a gradient has a run every few pixels.
    private func composite(black mask: inout [UInt8], stride: Int, x: Int, y: Int, width: Int, height: Int) {
        guard drawingPixelBytes == 4, !drawsGray, state.blend == .normal,
              layers.isEmpty ? storedBitsPerComponent == 8 : true else {
            var coverage = [UInt8](repeating: 0, count: pixelWidth * pixelHeight)
            for row in 0..<height {
                coverage.replaceSubrange((y + row) * pixelWidth + x..<(y + row) * pixelWidth + x + width,
                                         with: mask[row * stride..<row * stride + width])
            }
            return compositeCoverage(coverage, paint: Paint(), clear: false)
        }
        if let clip = state.clip {
            for row in 0..<height {
                for column in 0..<width {
                    mask[row * stride + column] = Self.coverageProduct(mask[row * stride + column],
                                                                       clip[(y + row) * pixelWidth + x + column])
                }
            }
        }
        let first = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
        let format = drawingLittleEndian ? (first ? PIXMAN_a8r8g8b8 : PIXMAN_r8g8b8a8)
            : (first ? PIXMAN_b8g8r8a8 : PIXMAN_a8b8g8r8)
        var black = pixman_color_t(red: 0, green: 0, blue: 0,
                                   alpha: UInt16((max(0, min(1, state.alpha)) * 255).rounded()) * 257)
        mask.withUnsafeMutableBytes { bytes in
            let source = pixman_image_create_solid_fill(&black)
            let shape = pixman_image_create_bits(PIXMAN_a8, Int32(width), Int32(height),
                bytes.baseAddress!.assumingMemoryBound(to: UInt32.self), Int32(stride))
            let destination = pixman_image_create_bits(format, Int32(pixelWidth), Int32(pixelHeight),
                drawingStorage.assumingMemoryBound(to: UInt32.self), Int32(drawingStride))
            defer { for image in [source, shape, destination] where image != nil { pixman_image_unref(image) } }
            guard let source, let shape, let destination else { nashiUnimplemented("CALayer.render(in:)") }
            pixman_image_composite32(PIXMAN_OP_OVER, source, shape, destination, 0, 0, 0, 0,
                                     Int32(x), Int32(y), Int32(width), Int32(height))
        }
    }
}
