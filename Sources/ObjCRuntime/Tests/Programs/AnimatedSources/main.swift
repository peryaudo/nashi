// SPDX-License-Identifier: Apache-2.0
// GIF and animated WebP sources: counts, composed frames in any order, and
// truncated data, and embedded ICC profiles. The files are 8 x 8 and
// hand-assembled; the WebP frames are lossless images from libwebp and the
// profiles are Little CMS's sRGB, as made or with one matrix entry changed.
import Foundation
import ImageIO

var checks = 0
func check(_ condition: Bool, _ what: String, line: UInt = #line) {
    checks += 1
    if !condition { print("line \(line): \(what)") }
}
func data(_ text: String) -> Data { Data(base64Encoded: text)! }
let gif = data("R0lGODlhCAAIAPIAAMgAAADIAAAAyP///wAAAAoUHigyPEZQWiH5BAQKAAAALAAAAAAIAAgAAAMnCAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACACQACH5BAkKAAQALAAAAAACAAIAAAMDGBGUACH5BAwKAAAALAQABAACAAIAAAMDKCKSACH5BAAKAAAALAcAAAACAAQAQAMGOCUVWFAJADs=")
let webp = data("UklGRrQAAABXRUJQVlA4WAoAAAASAAAABwAABwAAQU5JTQYAAAAAAAAAAABBTk1GKAAAAAAAAAAAAAcAAAcAAGQAAAJWUDhMDwAAAC8HwAEABxBFjv4HIqL/AQBBTk1GKAAAAAAAAAAAAAEAAAEAAGQAAANWUDhMDwAAAC8BQAAAB1DkiP4HIqL/AQBBTk1GKAAAAAIAAAIAAAEAAAEAAGQAAAJWUDhMDwAAAC8BQAAQBxBR5AIGIqL/AQA=")
let opaque = data("UklGRrQAAABXRUJQVlA4WAoAAAACAAAABwAABwAAQU5JTQYAAAAAAAAAAABBTk1GKAAAAAAAAAAAAAcAAAcAAGQAAAJWUDhMDwAAAC8HwAEABxBFjv4HIqL/AQBBTk1GKAAAAAAAAAAAAAEAAAEAAGQAAANWUDhMDwAAAC8BQAAAB1DkiP4HIqL/AQBBTk1GKAAAAAIAAAIAAAEAAAEAAGQAAAJWUDhMDwAAAC8BQAAABxBR5P4HIqL/AQA=")

struct Seen: Equatable {
    var alpha: CGImageAlphaInfo
    var pixels: [[UInt8]]
}
func see(_ source: CGImageSource, _ index: Int, _ points: [(Int, Int)]) -> Seen? {
    guard let image = CGImageSourceCreateImageAtIndex(source, index, [kCGImageSourceShouldCache: false] as CFDictionary),
          image.width == 8, image.height == 8, image.bytesPerRow == 32,
          let bytes = image.dataProvider?.data as Data? else { return nil }
    return Seen(alpha: image.alphaInfo, pixels: points.map { x, y in (0..<4).map { bytes[y * 32 + x * 4 + $0] } })
}

let red: [UInt8] = [200, 0, 0, 255], green: [UInt8] = [0, 200, 0, 255]
let blue: [UInt8] = [0, 0, 200, 255], white: [UInt8] = [255, 255, 255, 255]
let clear: [UInt8] = [0, 0, 0, 0]

let points = [(0, 0), (1, 1), (4, 4), (6, 0), (7, 0), (7, 1), (7, 2), (7, 3)]
let gifFrames = [
    Seen(alpha: .noneSkipLast, pixels: [red, red, red, red, red, red, red, red]),
    Seen(alpha: .last, pixels: [green, red, red, red, red, red, red, red]),
    Seen(alpha: .last, pixels: [clear, clear, blue, red, red, red, red, red]),
    Seen(alpha: .last, pixels: [clear, clear, red, red, white, green, blue, red]),
]
let animated = CGImageSourceCreateWithData(gif as CFData, nil)!
check(CGImageSourceGetCount(animated) == 4, "GIF count")
for index in [3, 0, 2, 1, 1, 3] {
    check(see(animated, index, points) == gifFrames[index], "GIF frame \(index): \(String(describing: see(animated, index, points)))")
}
check(see(animated, 4, points) == nil && see(animated, -1, points) == nil, "GIF outside")

// The third image's data stops before its terminator.
let cutData = Data(gif.prefix(142))
let cut = CGImageSourceCreateWithData(cutData as CFData, nil)!
check(CGImageSourceGetCount(cut) == 2, "cut GIF count")
check(see(cut, 1, points) == gifFrames[1], "cut GIF frame 1")
check(see(cut, 2, points) == nil, "cut GIF frame 2")

// A screen without pixels has its image and no picture of it.
var empty = gif
empty.replaceSubrange(6..<10, with: [0, 0, 0, 0])
let nothing = CGImageSourceCreateWithData(empty as CFData, nil)!
check(CGImageSourceGetCount(nothing) == 4, "empty screen count")
check(CGImageSourceCreateImageAtIndex(nothing, 0, nil) == nil, "empty screen image")

let webpPoints = [(0, 0), (1, 1), (4, 4), (6, 0)]
let webpFrames = [
    [red, red, red, red],
    [green, green, red, red],
    [clear, clear, [0, 0, 200, 128], red],
]
let moving = CGImageSourceCreateWithData(webp as CFData, nil)!
check(CGImageSourceGetCount(moving) == 3, "WebP count")
for index in [2, 0, 1, 1, 2] {
    check(see(moving, index, webpPoints) == Seen(alpha: .last, pixels: webpFrames[index]),
          "WebP frame \(index): \(String(describing: see(moving, index, webpPoints)))")
}
check(see(moving, 3, webpPoints) == nil, "WebP outside")

// Without the alpha flag a canvas keeps alpha only where it needs it.
let flat = CGImageSourceCreateWithData(opaque as CFData, nil)!
check(see(flat, 1, webpPoints) == Seen(alpha: .noneSkipLast, pixels: webpFrames[1]), "opaque WebP frame 1")
check(see(flat, 2, webpPoints) == Seen(alpha: .last, pixels: [clear, clear, blue, red]), "opaque WebP frame 2")

let short = CGImageSourceCreateWithData(webp.dropLast() as CFData, nil)!
check(CGImageSourceGetCount(short) == 0, "short WebP count")
check(CGImageSourceGetStatusAtIndex(short, 0) == .statusComplete, "short WebP status")
check(CGImageSourceCreateImageAtIndex(short, 0, nil) == nil, "short WebP image")

// An over blend truncates the straight result (memo U46).
let blended = CGImageSourceCreateWithData(data("UklGRoQAAABXRUJQVlA4WAoAAAASAAAABwAABwAAQU5JTQYAAAAAAAAAAABBTk1GKAAAAAAAAAAAAAcAAAcAAGQAAAJWUDhMDwAAAC8HwAEABxBFjv4HIqL/AQBBTk1GKAAAAAIAAAIAAAEAAAEAAGQAAABWUDhMDwAAAC8BQAAQBxBR5AIGIqL/AQA=") as CFData, nil)!
check(see(blended, 1, webpPoints) == Seen(alpha: .last, pixels: [red, red, [99, 0, 100, 255], red]),
      "WebP over blend: \(String(describing: see(blended, 1, webpPoints)))")

// An sRGB profile changes nothing; samples under another one are not converted.
for (name, text) in [("GIF", "R0lGODlhCAAIAPIAAMgAAADIAAAAyP///wAAAAoUHigyPEZQWiH/C0lDQ1JHQkcxMDEy/wAAAkxsY21zBEAAAG1udHJSR0IgWFlaIAfqAAwAFgAOAA4ALmFjc3BBUFBMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD21gABAAAAANMtbGNtcwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC2Rlc2MAAAEIAAAANmNwcnQAAAFAAAAATHd0cHQAAAGMAAAAFGNoYWQAAAGgAAAALHJYWVoAAAHMAAAAFGJYWVoAAAHgAAAAFGdYWVoAAAH0AAAAFHJUUkMAAAIIAAAAIGdUUkMAAAIIAAAAIGJUUkMAAAIIAAAAIGNocv9tAAACKAAAACRtbHVjAAAAAAAAAAEAAAAMZW5VUwAAABoAAAAcAHMAUgBHAEIAIABiAHUAaQBsAHQALQBpAG4AAG1sdWMAAAAAAAAAAQAAAAxlblVTAAAAMAAAABwATgBvACAAYwBvAHAAeQByAGkAZwBoAHQALAAgAHUAcwBlACAAZgByAGUAZQBsAHlYWVogAAAAAAAA9tYAAQAAAADTLXNmMzIAAAAAAAEMQgAABd7///MlAAAHkwAA/ZD///uh///9ogAAA9wAAMBuWFlaIAAAAAAAAG+gAAA49QAAA5BYWVogAAAAAAAAJJ8AAA+EAAC2w1hZWiAAAAAAAABOYpcAALeHAAAY2XBhcmEAAAAAAAMAAAACZmYAAPKnAAANWQAAE9AAAApbY2hybQAAAAAAAwAAAACj1wAAVHsAAEzNAACZmgAAJmYAAA9cACH5BAQKAAAALAAAAAAIAAgAAAMnCAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACACQADs="), ("WebP", "UklGRoICAABXRUJQVlA4WAoAAAAgAAAABwAABwAASUNDUEwCAAAAAAJMbGNtcwRAAABtbnRyUkdCIFhZWiAH6gAMABYADgAOAC5hY3NwQVBQTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9tYAAQAAAADTLWxjbXMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAtkZXNjAAABCAAAADZjcHJ0AAABQAAAAEx3dHB0AAABjAAAABRjaGFkAAABoAAAACxyWFlaAAABzAAAABRiWFlaAAAB4AAAABRnWFlaAAAB9AAAABRyVFJDAAACCAAAACBnVFJDAAACCAAAACBiVFJDAAACCAAAACBjaHJtAAACKAAAACRtbHVjAAAAAAAAAAEAAAAMZW5VUwAAABoAAAAcAHMAUgBHAEIAIABiAHUAaQBsAHQALQBpAG4AAG1sdWMAAAAAAAAAAQAAAAxlblVTAAAAMAAAABwATgBvACAAYwBvAHAAeQByAGkAZwBoAHQALAAgAHUAcwBlACAAZgByAGUAZQBsAHlYWVogAAAAAAAA9tYAAQAAAADTLXNmMzIAAAAAAAEMQgAABd7///MlAAAHkwAA/ZD///uh///9ogAAA9wAAMBuWFlaIAAAAAAAAG+gAAA49QAAA5BYWVogAAAAAAAAJJ8AAA+EAAC2w1hZWiAAAAAAAABilwAAt4cAABjZcGFyYQAAAAAAAwAAAAJmZgAA8qcAAA1ZAAAT0AAACltjaHJtAAAAAAADAAAAAKPXAABUewAATM0AAJmaAAAmZgAAD1xWUDhMDwAAAC8HwAEABxBFjv4HIqL/AQA=")] {
    let tagged = CGImageSourceCreateWithData(data(text) as CFData, nil)!
    check(see(tagged, 0, [(0, 0)])?.pixels == [red], "\(name) with an sRGB profile")
}
let foreign = ["gif-profile": "R0lGODlhCAAIAPIAAMgAAADIAAAAyP///wAAAAoUHigyPEZQWiH/C0lDQ1JHQkcxMDEy/wAAAkxsY21zBEAAAG1udHJSR0IgWFlaIAfqAAwAFgAOAA4ALmFjc3BBUFBMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD21gABAAAAANMtbGNtcwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC2Rlc2MAAAEIAAAANmNwcnQAAAFAAAAATHd0cHQAAAGMAAAAFGNoYWQAAAGgAAAALHJYWVoAAAHMAAAAFGJYWVoAAAHgAAAAFGdYWVoAAAH0AAAAFHJUUkMAAAIIAAAAIGdUUkMAAAIIAAAAIGJUUkMAAAIIAAAAIGNocv9tAAACKAAAACRtbHVjAAAAAAAAAAEAAAAMZW5VUwAAABoAAAAcAHMAUgBHAEIAIABiAHUAaQBsAHQALQBpAG4AAG1sdWMAAAAAAAAAAQAAAAxlblVTAAAAMAAAABwATgBvACAAYwBvAHAAeQByAGkAZwBoAHQALAAgAHUAcwBlACAAZgByAGUAZQBsAHlYWVogAAAAAAAA9tYAAQAAAADTLXNmMzIAAAAAAAEMQgAABd7///MlAAAHkwAA/ZD///uh///9ogAAA9wAAMBuWFlaIAAAAAAAAIDoAAA49QAAA5BYWVogAAAAAAAAJJ8AAA+EAAC2w1hZWiAAAAAAAABOYpcAALeHAAAY2XBhcmEAAAAAAAMAAAACZmYAAPKnAAANWQAAE9AAAApbY2hybQAAAAAAAwAAAACj1wAAVHsAAEzNAACZmgAAJmYAAA9cACH5BAQKAAAALAAAAAAIAAgAAAMnCAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACAAACACQADs=", "webp-profile": "UklGRoICAABXRUJQVlA4WAoAAAAgAAAABwAABwAASUNDUEwCAAAAAAJMbGNtcwRAAABtbnRyUkdCIFhZWiAH6gAMABYADgAOAC5hY3NwQVBQTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9tYAAQAAAADTLWxjbXMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAtkZXNjAAABCAAAADZjcHJ0AAABQAAAAEx3dHB0AAABjAAAABRjaGFkAAABoAAAACxyWFlaAAABzAAAABRiWFlaAAAB4AAAABRnWFlaAAAB9AAAABRyVFJDAAACCAAAACBnVFJDAAACCAAAACBiVFJDAAACCAAAACBjaHJtAAACKAAAACRtbHVjAAAAAAAAAAEAAAAMZW5VUwAAABoAAAAcAHMAUgBHAEIAIABiAHUAaQBsAHQALQBpAG4AAG1sdWMAAAAAAAAAAQAAAAxlblVTAAAAMAAAABwATgBvACAAYwBvAHAAeQByAGkAZwBoAHQALAAgAHUAcwBlACAAZgByAGUAZQBsAHlYWVogAAAAAAAA9tYAAQAAAADTLXNmMzIAAAAAAAEMQgAABd7///MlAAAHkwAA/ZD///uh///9ogAAA9wAAMBuWFlaIAAAAAAAAIDoAAA49QAAA5BYWVogAAAAAAAAJJ8AAA+EAAC2w1hZWiAAAAAAAABilwAAt4cAABjZcGFyYQAAAAAAAwAAAAJmZgAA8qcAAA1ZAAAT0AAACltjaHJtAAAAAAADAAAAAKPXAABUewAATM0AAJmaAAAmZgAAD1xWUDhMDwAAAC8HwAEABxBFjv4HIqL/AQA="]
if CommandLine.arguments.count > 1 {
    let tagged = CGImageSourceCreateWithData(data(foreign[CommandLine.arguments[1]]!) as CFData, nil)!
    precondition(CGImageSourceGetCount(tagged) == 1)
    _ = CGImageSourceCreateImageAtIndex(tagged, 0, nil)
    print("returned")
    exit(0)
}

// A screen that cannot be allocated gives no image. The limit on the address
// space makes the 17 GB canvas fail on every machine.
var limit = rlimit(rlim_cur: 1 << 32, rlim_max: 1 << 32)
precondition(setrlimit(__rlimit_resource_t(RLIMIT_AS.rawValue), &limit) == 0)
var vast = gif
vast.replaceSubrange(6..<10, with: [255, 255, 255, 255])
let huge = CGImageSourceCreateWithData(vast as CFData, nil)!
check(CGImageSourceGetCount(huge) == 4, "vast screen count")
check(CGImageSourceCreateImageAtIndex(huge, 0, nil) == nil, "vast screen image")

// An update replaces what was read of the earlier data.
let updated = CGImageSourceCreateIncremental(nil)
CGImageSourceUpdateData(updated, cutData as CFData, false)
check(CGImageSourceGetCount(updated) == 2, "count before the update")
CGImageSourceUpdateData(updated, gif as CFData, true)
check(CGImageSourceGetCount(updated) == 4, "count after the update")

print("checks: \(checks)")
