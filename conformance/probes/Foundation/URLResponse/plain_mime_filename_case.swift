// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_mime_filename_case(_ r: Recorder) {
    let url = URL(string: "https://example.com/download")!
    let types = [
        "application/epub+zip", "application/gzip", "application/java-archive", "application/json",
        "application/ld+json", "application/msword", "application/octet-stream", "application/ogg",
        "application/pdf", "application/pkcs7-mime", "application/rtf", "application/sql",
        "application/vnd.apple.mpegurl", "application/vnd.ms-excel", "application/vnd.ms-powerpoint", "application/vnd.oasis.opendocument.spreadsheet",
        "application/vnd.oasis.opendocument.text", "application/vnd.openxmlformats-officedocument.presentationml.presentation", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        "application/wasm", "application/x-7z-compressed", "application/x-nashi-probe", "application/x-tar",
        "application/xhtml+xml", "application/xml", "application/yaml", "application/zip",
        "audio/aac", "audio/flac", "audio/mp4", "audio/mpeg",
        "audio/ogg", "audio/wav", "audio/wave", "audio/x-wav",
        "font/otf", "font/ttf", "font/woff", "font/woff2",
        "image/avif", "image/bmp", "image/gif", "image/heic",
        "image/heic-sequence", "image/heif", "image/jpeg", "image/png",
        "image/svg+xml", "image/tiff", "image/vnd.microsoft.icon", "image/webp",
        "image/x-icon", "image/x-nashi-probe", "model/gltf+json", "model/gltf-binary",
        "model/usdz+zip", "text/calendar", "text/css", "text/csv",
        "text/html", "text/javascript", "text/markdown", "text/plain",
        "text/tab-separated-values", "text/vcard", "text/xml", "video/mp4",
        "video/mpeg", "video/ogg", "video/quicktime", "video/webm",
        "x/y",
    ]
    for type in types {
        for spelling in [type, type.uppercased()] {
            let response = URLResponse(url: url, mimeType: spelling,
                                       expectedContentLength: -1, textEncodingName: nil)
            r.record(spelling, response.suggestedFilename)
        }
    }
}
