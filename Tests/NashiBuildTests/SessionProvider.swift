// SPDX-License-Identifier: Apache-2.0

import Glibc
import NashiHost
import CNashiPNG

let pixels: [UInt8] = [
    255, 0, 0, 255, 0, 255, 0, 128,
    0, 0, 255, 0, 19, 43, 81, 192
]

if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "verify-window" {
    var reader = png_image()
    reader.version = UInt32(PNG_IMAGE_VERSION)
    defer { png_image_free(&reader) }
    precondition(png_image_begin_read_from_file(&reader, CommandLine.arguments[2]) == 1)
    let width = 402 * 3, height = 874 * 3
    precondition(reader.width == UInt32(width) && reader.height == UInt32(height))
    reader.format = UInt32(PNG_FORMAT_FLAG_COLOR | PNG_FORMAT_FLAG_ALPHA)
    var decoded = [UInt8](repeating: 0, count: width * height * 4)
    let result = decoded.withUnsafeMutableBytes {
        png_image_finish_read(&reader, nil, $0.baseAddress, 0, nil)
    }
    precondition(result == 1)
    func expect(_ x: Int, _ y: Int, _ color: [UInt8]) {
        let offset = (y * width + x) * 4
        precondition(Array(decoded[offset..<(offset + 4)]) == color,
                     "Unexpected color at \(x), \(y): \(decoded[offset..<(offset + 4)])")
    }
    // Check both interior and adjacent exterior pixels at the scaled frame edges.
    expect(30, 60, [255, 0, 0, 255])
    expect(329, 179, [255, 0, 0, 255])
    expect(29, 60, [255, 255, 255, 255])
    expect(330, 179, [255, 255, 255, 255])
    expect(600, 900, [0, 0, 255, 255])
    expect(719, 989, [0, 0, 255, 255])
    expect(600, 899, [255, 255, 255, 255])
    expect(719, 990, [255, 255, 255, 255])
} else if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "verify" {
    var reader = png_image()
    reader.version = UInt32(PNG_IMAGE_VERSION)
    defer { png_image_free(&reader) }
    precondition(png_image_begin_read_from_file(&reader, CommandLine.arguments[2]) == 1)
    precondition(reader.width == 2 && reader.height == 2)
    reader.format = UInt32(PNG_FORMAT_FLAG_COLOR | PNG_FORMAT_FLAG_ALPHA)
    var decoded = [UInt8](repeating: 0, count: pixels.count)
    let result = decoded.withUnsafeMutableBytes {
        png_image_finish_read(&reader, nil, $0.baseAddress, 0, nil)
    }
    precondition(result == 1 && decoded == pixels)
} else {
    let empty = CommandLine.arguments.contains("empty")
    let scale = CommandLine.arguments.contains("invalid-scale") ? 0 :
        CommandLine.arguments.contains("overflow") ? Int.max : 2
    let width = CommandLine.arguments.contains("overflow") ? 2 :
        CommandLine.arguments.contains("invalid-width") ? -1 : 1
    let height = CommandLine.arguments.contains("invalid-height") ? 0 : 1
    let buffer = CommandLine.arguments.contains("invalid-buffer") ? [] : pixels
    var input = ""
    var focused = false
    let busy = CommandLine.arguments.contains("busy")
    let hang = CommandLine.arguments.contains("hang")
    // Keeps the thread that serves the requests, as a busy or a hung app keeps its main thread.
    func hold() {
        if busy { sleep(40) }
        guard hang else { return }
        // A process of the app's own, which must not hold the request's connection open.
        var child = pid_t()
        let arguments = [strdup("sleep"), strdup("600"), nil]
        precondition(posix_spawn(&child, "/bin/sleep", nil, nil, arguments, environ) == 0)
        let line = Array("holding \(child)\n".utf8)
        precondition(write(STDOUT_FILENO, line, line.count) == line.count)
        sleep(600)
    }
    let server = try SessionRequestServer(
        tree: {
            hold()
            if empty { return nil }
            if focused { return input }
            return #"{"root":{"class":"FixedView","frame":[0,0,1,1]}}"#
        },
        screenshot: {
            hold()
            return empty ? nil : SessionImage(width: width, height: height, scale: scale, rgba: buffer)
        },
        tap: { x, y in
            hold()
            guard x >= 0, x < 1, y >= 0, y < 1 else { return false }
            focused = true
            input = "{}"
            return true
        },
        type: { text in
            guard focused else { return false }
            input = text
            return true
        }
    )!
    while true {
        try server.serveNextRequest(timeoutMilliseconds: -1)
    }
}
